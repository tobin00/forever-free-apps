import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/mc_quiz_state.dart';
import '../models/quiz_result.dart';
import '../providers/multiple_choice_quiz_provider.dart';
import 'mc_quiz_body.dart';

/// A multiple-choice round driven by [provider]; at the end it opens the
/// results screen.
class MCQuizScreen extends ConsumerWidget {
  final NotifierProvider<MCQuizNotifier, MCQuizState> provider;
  final String title;

  /// The route this round lives at, for "Play again".
  final String route;

  /// Quitting shows the results so far instead of going home.
  final bool resultsOnQuit;

  /// Called once when the round is finished (not when quit).
  final void Function(WidgetRef ref, MCQuizState state)? onFinished;

  const MCQuizScreen({
    super.key,
    required this.provider,
    required this.title,
    required this.route,
    this.resultsOnQuit = false,
    this.onFinished,
  });

  QuizResult _result(MCQuizState s) => QuizResult.fromState(
        s,
        title: title,
        againRoute: route,
        restart: (ref) {
          ref.read(provider.notifier).clearSaved();
          ref.invalidate(provider);
        },
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(provider);

    ref.listen<MCQuizState>(provider, (prev, next) {
      if (next.isComplete && !(prev?.isComplete ?? false)) {
        onFinished?.call(ref, next);
        context.go('/quiz-results', extra: _result(next));
      }
    });

    if (state.isComplete || state.questions.isEmpty) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return MCQuizBody(
      state: state,
      onAnswer: (iso) => ref.read(provider.notifier).answer(iso),
      onNext: () => ref.read(provider.notifier).next(),
      onQuit: resultsOnQuit && state.rightCount + state.wrongCount > 0
          ? () => context.go('/quiz-results', extra: _result(state))
          : () => context.go('/'),
    );
  }
}
