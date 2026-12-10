import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/countries.dart';
import '../models/country.dart';
import 'mistakes_provider.dart';
import 'progress_provider.dart';
import 'saved_quiz.dart';

enum TypingAnswerStatus { unanswered, correct, soClose, wrong }

class TypingQuizState {
  final List<Country> countries;
  final int currentIndex;
  final TypingAnswerStatus status;
  final int rightCount;
  final int wrongCount;
  final bool isComplete;
  final int streak;
  final int bestStreak;

  /// Wrong answers: the right country's ISO code and what was typed.
  final List<(String, String)> misses;

  const TypingQuizState({
    required this.countries,
    this.currentIndex = 0,
    this.status = TypingAnswerStatus.unanswered,
    this.rightCount = 0,
    this.wrongCount = 0,
    this.isComplete = false,
    this.streak = 0,
    this.bestStreak = 0,
    this.misses = const [],
  });

  Country get currentCountry => countries[currentIndex];
  int get answeredCount => rightCount + wrongCount;

  Map<String, dynamic> toJson() => {
        'countries': [for (final c in countries) c.isoCode],
        'index': currentIndex,
        'status': status.name,
        'right': rightCount,
        'wrong': wrongCount,
        'streak': streak,
        'bestStreak': bestStreak,
        'misses': [
          for (final (iso, typed) in misses) [iso, typed]
        ],
      };

  /// Rebuilds a saved round; throws [FormatException] if it does not fit.
  factory TypingQuizState.fromJson(Map<String, dynamic> j) {
    final countries = [
      for (final iso in j['countries'] as List) countryForIso(iso as String)
    ];
    final index = j['index'] as int;
    if (countries.isEmpty || index < 0 || index >= countries.length) {
      throw const FormatException('Saved round does not fit');
    }
    return TypingQuizState(
      countries: countries,
      currentIndex: index,
      status: TypingAnswerStatus.values.firstWhere(
        (v) => v.name == j['status'],
        orElse: () => TypingAnswerStatus.unanswered,
      ),
      rightCount: j['right'] as int,
      wrongCount: j['wrong'] as int,
      streak: j['streak'] as int? ?? 0,
      bestStreak: j['bestStreak'] as int? ?? 0,
      misses: [
        for (final m in j['misses'] as List? ?? const [])
          (m[0] as String, m[1] as String)
      ],
    );
  }
  int get total => countries.length;
  bool get isAnswered => status != TypingAnswerStatus.unanswered;

  TypingQuizState copyWith({
    int? currentIndex,
    TypingAnswerStatus? status,
    int? rightCount,
    int? wrongCount,
    bool? isComplete,
    int? streak,
    int? bestStreak,
    List<(String, String)>? misses,
  }) {
    return TypingQuizState(
      countries: countries,
      currentIndex: currentIndex ?? this.currentIndex,
      status: status ?? this.status,
      rightCount: rightCount ?? this.rightCount,
      wrongCount: wrongCount ?? this.wrongCount,
      isComplete: isComplete ?? this.isComplete,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      misses: misses ?? this.misses,
    );
  }
}

class TypingQuizNotifier extends Notifier<TypingQuizState> {
  /// Identifies this round for mastery: a flag counts once per session.
  final int session = DateTime.now().microsecondsSinceEpoch;

  @override
  TypingQuizState build() {
    final shuffled = [...CountriesData.all]..shuffle(Random());
    return TypingQuizState(countries: shuffled);
  }

  /// Picks up a saved round where it was left.
  void restore(TypingQuizState saved) => state = saved;

  /// Forgets the saved round, for a fresh start.
  Future<void> clearSaved() => SavedQuizStore.clear(SavedQuizStore.typing);

  void _persist() {
    if (state.isComplete) {
      SavedQuizStore.clear(SavedQuizStore.typing);
    } else {
      SavedQuizStore.save(SavedQuizStore.typing, state.toJson());
    }
  }

  void submit(String input) {
    if (state.isAnswered) return;
    final correct = state.currentCountry.name;
    final dist = _levenshtein(
      input.trim().toLowerCase(),
      correct.toLowerCase(),
    );
    final status = dist == 0
        ? TypingAnswerStatus.correct
        : dist == 1
            ? TypingAnswerStatus.soClose
            : TypingAnswerStatus.wrong;

    final iso = state.currentCountry.isoCode;
    if (status == TypingAnswerStatus.correct) {
      ref.read(mistakesProvider.notifier).removeMistake(iso);
    } else {
      ref.read(mistakesProvider.notifier).addMistake(iso);
    }
    ref.read(progressProvider.notifier).record(iso,
        correct: status == TypingAnswerStatus.correct, session: session);

    final right = status == TypingAnswerStatus.correct;
    final streak = right ? state.streak + 1 : 0;
    state = state.copyWith(
      streak: streak,
      bestStreak: streak > state.bestStreak ? streak : state.bestStreak,
      misses: right ? null : [...state.misses, (iso, input.trim())],
      status: status,
      rightCount: status == TypingAnswerStatus.correct
          ? state.rightCount + 1
          : state.rightCount,
      wrongCount: status != TypingAnswerStatus.correct
          ? state.wrongCount + 1
          : state.wrongCount,
    );
    _persist();
  }

  void next() {
    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.countries.length) {
      state = state.copyWith(isComplete: true);
    } else {
      state = state.copyWith(
        currentIndex: nextIndex,
        status: TypingAnswerStatus.unanswered,
      );
    }
    _persist();
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final m = a.length;
    final n = b.length;
    final dp = List.generate(m + 1, (i) => List.filled(n + 1, 0));

    for (var i = 0; i <= m; i++) {
      dp[i][0] = i;
    }
    for (var j = 0; j <= n; j++) {
      dp[0][j] = j;
    }

    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        if (a[i - 1] == b[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1];
        } else {
          dp[i][j] = 1 +
              [dp[i - 1][j], dp[i][j - 1], dp[i - 1][j - 1]]
                  .reduce((v, e) => v < e ? v : e);
        }
      }
    }

    return dp[m][n];
  }
}

final typingQuizProvider =
    NotifierProvider<TypingQuizNotifier, TypingQuizState>(
  TypingQuizNotifier.new,
);
