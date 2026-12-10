import '../providers/saved_quiz.dart';
import 'quiz_question.dart';

/// A question answered wrongly: the right country and the one picked.
class Miss {
  final String correctIso;
  final String pickedIso;
  const Miss(this.correctIso, this.pickedIso);
}

/// Shared state for all multiple-choice-style quiz modes
/// (Multiple Choice, Mistakes, Tricky Flags, Custom, Daily).
class MCQuizState {
  final List<QuizQuestion> questions;
  final int currentIndex;

  /// ISO code the user tapped; null = not yet answered.
  final String? selectedIsoCode;

  final int rightCount;
  final int wrongCount;
  final bool isComplete;

  /// Right answers in a row, and the best run this round.
  final int streak;
  final int bestStreak;

  /// Arcade score: each right answer scores 100 × the combo (1–5).
  final int score;

  /// Points the last answer scored (0 for a miss).
  final int lastPoints;

  final List<Miss> misses;

  /// Flags mastered during this round, in order.
  final List<String> newStamps;

  const MCQuizState({
    required this.questions,
    this.currentIndex = 0,
    this.selectedIsoCode,
    this.rightCount = 0,
    this.wrongCount = 0,
    this.isComplete = false,
    this.streak = 0,
    this.bestStreak = 0,
    this.score = 0,
    this.lastPoints = 0,
    this.misses = const [],
    this.newStamps = const [],
  });

  QuizQuestion get currentQuestion => questions[currentIndex];
  int get total => questions.length;
  bool get isAnswered => selectedIsoCode != null;
  bool get answeredRight =>
      isAnswered && selectedIsoCode == currentQuestion.correct.isoCode;

  /// The combo multiplier the next right answer earns.
  int get combo => (streak + 1).clamp(1, 5);

  /// True when the current question's flag was mastered by this answer.
  bool get justMastered =>
      answeredRight && newStamps.contains(currentQuestion.correct.isoCode);

  MCQuizState copyWith({
    List<QuizQuestion>? questions,
    int? currentIndex,
    String? selectedIsoCode,
    int? rightCount,
    int? wrongCount,
    bool? isComplete,
    bool clearSelected = false,
    int? streak,
    int? bestStreak,
    int? score,
    int? lastPoints,
    List<Miss>? misses,
    List<String>? newStamps,
  }) {
    return MCQuizState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedIsoCode:
          clearSelected ? null : (selectedIsoCode ?? this.selectedIsoCode),
      rightCount: rightCount ?? this.rightCount,
      wrongCount: wrongCount ?? this.wrongCount,
      isComplete: isComplete ?? this.isComplete,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      score: score ?? this.score,
      lastPoints: lastPoints ?? this.lastPoints,
      misses: misses ?? this.misses,
      newStamps: newStamps ?? this.newStamps,
    );
  }

  /// How many questions have been answered so far.
  int get answeredCount => rightCount + wrongCount;

  Map<String, dynamic> toJson() => {
        'questions': [
          for (final q in questions)
            {
              'c': q.correct.isoCode,
              'o': [for (final o in q.options) o.isoCode],
              'f': q.isFlagToName,
            }
        ],
        'index': currentIndex,
        'selected': selectedIsoCode,
        'right': rightCount,
        'wrong': wrongCount,
        'streak': streak,
        'bestStreak': bestStreak,
        'score': score,
        'lastPoints': lastPoints,
        'misses': [
          for (final m in misses) [m.correctIso, m.pickedIso]
        ],
        'stamps': newStamps,
      };

  /// Rebuilds a saved round; throws [FormatException] if it does not fit.
  factory MCQuizState.fromJson(Map<String, dynamic> j) {
    final questions = [
      for (final q in j['questions'] as List)
        QuizQuestion(
          correct: countryForIso(q['c'] as String),
          options: [for (final o in q['o'] as List) countryForIso(o as String)],
          isFlagToName: q['f'] as bool,
        )
    ];
    final index = j['index'] as int;
    if (questions.isEmpty || index < 0 || index >= questions.length) {
      throw const FormatException('Saved round does not fit');
    }
    return MCQuizState(
      questions: questions,
      currentIndex: index,
      selectedIsoCode: j['selected'] as String?,
      rightCount: j['right'] as int,
      wrongCount: j['wrong'] as int,
      streak: j['streak'] as int? ?? 0,
      bestStreak: j['bestStreak'] as int? ?? 0,
      score: j['score'] as int? ?? 0,
      lastPoints: j['lastPoints'] as int? ?? 0,
      misses: [
        for (final m in j['misses'] as List? ?? const [])
          Miss(m[0] as String, m[1] as String)
      ],
      newStamps: [for (final s in j['stamps'] as List? ?? const []) s as String],
    );
  }
}
