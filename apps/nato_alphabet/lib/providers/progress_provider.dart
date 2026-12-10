import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/common_words.dart';
import 'theme_mode_provider.dart';

/// Right answers in a row, each in a different round, that make a letter
/// "known".
const knownStreak = 3;

/// How one letter is going.
class LetterProgress {
  /// Right answers in a row, counting at most one per round.
  final int streak;

  /// The round that last counted towards [streak].
  final int lastRound;

  /// Whether the letter is known. Once known it stays known, even after a
  /// later miss, so the count on Home never goes backwards.
  final bool known;

  const LetterProgress(
      {this.streak = 0, this.lastRound = 0, this.known = false});

  Map<String, dynamic> toJson() =>
      {'s': streak, 'r': lastRound, if (known) 'k': 1};

  factory LetterProgress.fromJson(Map<String, dynamic> j) => LetterProgress(
        streak: (j['s'] as num?)?.toInt() ?? 0,
        lastRound: (j['r'] as num?)?.toInt() ?? 0,
        known: j['k'] != null,
      );
}

/// Everything the streak, the known letters and today's word remember
/// between visits. Kept on the phone only.
class ProgressState {
  final Map<String, LetterProgress> letters;

  /// Days in a row with at least one answer, ending on [lastPlayedDay].
  final int dayStreak;
  final int bestDayStreak;
  final String? lastPlayedDay;

  /// The days played recently (for the week strip on Home), newest last.
  final List<String> playedDays;

  /// The last day today's word was spelled.
  final String? dailyDoneDay;

  /// The best score so far in each kind of round ("letters", "voice").
  final Map<String, int> bestScores;

  /// A counter that gives each round its own number.
  final int rounds;

  const ProgressState({
    this.letters = const {},
    this.dayStreak = 0,
    this.bestDayStreak = 0,
    this.lastPlayedDay,
    this.playedDays = const [],
    this.dailyDoneDay,
    this.bestScores = const {},
    this.rounds = 0,
  });

  bool isKnown(String letter) => letters[letter]?.known ?? false;

  int get knownCount => letters.values.where((l) => l.known).length;

  /// The day streak as of [today]: it lapses after a whole day without play.
  int currentDayStreak(DateTime today) {
    if (lastPlayedDay == null) return 0;
    final t = dayKey(today);
    final y = dayKey(today.subtract(const Duration(days: 1)));
    return lastPlayedDay == t || lastPlayedDay == y ? dayStreak : 0;
  }

  bool playedOn(DateTime day) => playedDays.contains(dayKey(day));

  bool dailyDoneOn(DateTime today) => dailyDoneDay == dayKey(today);

  ProgressState copyWith({
    Map<String, LetterProgress>? letters,
    int? dayStreak,
    int? bestDayStreak,
    String? lastPlayedDay,
    List<String>? playedDays,
    String? dailyDoneDay,
    Map<String, int>? bestScores,
    int? rounds,
  }) =>
      ProgressState(
        letters: letters ?? this.letters,
        dayStreak: dayStreak ?? this.dayStreak,
        bestDayStreak: bestDayStreak ?? this.bestDayStreak,
        lastPlayedDay: lastPlayedDay ?? this.lastPlayedDay,
        playedDays: playedDays ?? this.playedDays,
        dailyDoneDay: dailyDoneDay ?? this.dailyDoneDay,
        bestScores: bestScores ?? this.bestScores,
        rounds: rounds ?? this.rounds,
      );

  Map<String, dynamic> toJson() => {
        'letters': {for (final e in letters.entries) e.key: e.value.toJson()},
        'dayStreak': dayStreak,
        'bestDayStreak': bestDayStreak,
        'lastPlayedDay': lastPlayedDay,
        'playedDays': playedDays,
        'dailyDoneDay': dailyDoneDay,
        'bestScores': bestScores,
        'rounds': rounds,
      };

  factory ProgressState.fromJson(Map<String, dynamic> j) => ProgressState(
        letters: {
          for (final e in ((j['letters'] as Map?) ?? {}).entries)
            e.key as String: LetterProgress.fromJson(
                Map<String, dynamic>.from(e.value as Map)),
        },
        dayStreak: (j['dayStreak'] as num?)?.toInt() ?? 0,
        bestDayStreak: (j['bestDayStreak'] as num?)?.toInt() ?? 0,
        lastPlayedDay: j['lastPlayedDay'] as String?,
        playedDays: [
          for (final d in (j['playedDays'] as List?) ?? const []) d as String
        ],
        dailyDoneDay: j['dailyDoneDay'] as String?,
        bestScores: {
          for (final e in ((j['bestScores'] as Map?) ?? {}).entries)
            e.key as String: (e.value as num).toInt(),
        },
        rounds: (j['rounds'] as num?)?.toInt() ?? 0,
      );
}

/// A calendar day in local time, as "2026-12-06".
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The clock the app reads; tests replace it.
DateTime Function() clock = DateTime.now;

final _dailyPool =
    CommonWords.words.where((w) => w.length >= 4).toList(growable: false);

/// Today's word: the same for everyone on a given day, picked on the phone
/// from the word list (no network). Words of four to six letters only, so it
/// is a fair challenge.
String dailyWord(DateTime day) {
  final pool = _dailyPool;
  final daysSinceEpoch = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(2026, 1, 1))
      .inDays;
  // A fixed stride that shares no factor with typical pool sizes walks the
  // whole list before repeating, without neighboring days looking alike.
  final i = (daysSinceEpoch * 7919) % pool.length;
  return pool[i < 0 ? i + pool.length : i];
}

class ProgressNotifier extends Notifier<ProgressState> {
  static const _key = 'progress_v1';

  @override
  ProgressState build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) return const ProgressState();
    try {
      return ProgressState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // A corrupt record starts afresh rather than crashing.
      return const ProgressState();
    }
  }

  void _save() {
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(state.toJson()));
  }

  /// Starts a new round and returns its number. Each letter counts at most
  /// once per round towards becoming known.
  int newRound() {
    final n = state.rounds + 1;
    state = state.copyWith(rounds: n);
    _save();
    return n;
  }

  /// Records an answer for [letter] in round [round]. Returns true when this
  /// answer makes the letter known.
  bool record(String letter, {required bool correct, required int round}) {
    final newlyKnown = _record(letter, correct: correct, round: round);
    _save();
    return newlyKnown;
  }

  /// A word spelled with every letter right: each letter counts once, in a
  /// round of its own, and today's word is marked done if [daily]. Saved once.
  void recordWord(String word, {required bool daily}) {
    final round = state.rounds + 1;
    state = state.copyWith(rounds: round);
    for (final letter in word.split('').toSet()) {
      _record(letter, correct: true, round: round);
    }
    if (daily) {
      final now = clock();
      state = _played(state.copyWith(dailyDoneDay: dayKey(now)), now);
    }
    _save();
  }

  bool _record(String letter, {required bool correct, required int round}) {
    final now = clock();
    final old = state.letters[letter] ?? const LetterProgress();
    LetterProgress next;
    var newlyKnown = false;
    if (!correct) {
      next = LetterProgress(lastRound: old.lastRound, known: old.known);
    } else if (old.lastRound == round) {
      next = old; // already counted in this round
    } else {
      final streak = old.streak + 1;
      final known = old.known || streak >= knownStreak;
      newlyKnown = known && !old.known;
      next = LetterProgress(streak: streak, lastRound: round, known: known);
    }
    state =
        _played(state.copyWith(letters: {...state.letters, letter: next}), now);
    return newlyKnown;
  }

  /// Records that today's word was spelled.
  void completeDaily() {
    final now = clock();
    state = _played(state.copyWith(dailyDoneDay: dayKey(now)), now);
    _save();
  }

  /// Records a finished round's score. Returns the previous best (0 if none).
  int recordScore(String kind, int score) {
    final previous = state.bestScores[kind] ?? 0;
    if (score > previous) {
      state = state.copyWith(bestScores: {...state.bestScores, kind: score});
      _save();
    }
    return previous;
  }

  /// Wipes the streak, known letters and scores (Settings).
  void reset() {
    // The round counter carries on, so a round still open in a quiz can't
    // share its number with a new one.
    state = ProgressState(rounds: state.rounds);
    _save();
  }

  ProgressState _played(ProgressState s, DateTime now) {
    final today = dayKey(now);
    if (s.lastPlayedDay == today) return s;
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    final streak = s.lastPlayedDay == yesterday ? s.dayStreak + 1 : 1;
    final days = [...s.playedDays, today];
    return s.copyWith(
      lastPlayedDay: today,
      dayStreak: streak,
      bestDayStreak: streak > s.bestDayStreak ? streak : s.bestDayStreak,
      playedDays: days.length > 14 ? days.sublist(days.length - 14) : days,
    );
  }
}

final progressProvider =
    NotifierProvider<ProgressNotifier, ProgressState>(ProgressNotifier.new);
