import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mc_quiz_state.dart';

/// What the results screen shows after a round.
class QuizResult {
  final String title;
  final int right;
  final int wrong;
  final int bestStreak;
  final int score;
  final List<Miss> misses;
  final List<String> newStamps;

  /// True when the round was played to the end, false when it was quit
  /// part way (its place is then saved for resuming).
  final bool finished;

  /// Where "Play again" goes, or null to offer only "Home".
  final String? againRoute;

  /// Resets the round's provider before playing again.
  final void Function(WidgetRef ref)? restart;

  const QuizResult({
    required this.title,
    required this.right,
    required this.wrong,
    this.bestStreak = 0,
    this.score = 0,
    this.misses = const [],
    this.newStamps = const [],
    this.finished = true,
    this.againRoute,
    this.restart,
  });

  factory QuizResult.fromState(MCQuizState s,
          {required String title,
          String? againRoute,
          void Function(WidgetRef ref)? restart}) =>
      QuizResult(
        title: title,
        right: s.rightCount,
        wrong: s.wrongCount,
        bestStreak: s.bestStreak,
        score: s.score,
        misses: s.misses,
        newStamps: s.newStamps,
        finished: s.isComplete,
        againRoute: againRoute,
        restart: restart,
      );

  int get total => right + wrong;
}
