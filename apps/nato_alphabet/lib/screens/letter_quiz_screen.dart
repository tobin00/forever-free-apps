import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app.dart';
import '../data/nato_alphabet.dart';
import '../models/round_result.dart';
import '../providers/audio_provider.dart';
import '../providers/letter_quiz_provider.dart';
import '../providers/progress_provider.dart';
import '../theme/notes_theme.dart';
import '../widgets/ui.dart';

class LetterQuizScreen extends ConsumerWidget {
  const LetterQuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(letterQuizProvider);
    final notifier = ref.read(letterQuizProvider.notifier);

    void finish() {
      final s = ref.read(letterQuizProvider);
      final previousBest = s.ratings.isEmpty
          ? 0
          : ref
              .read(progressProvider.notifier)
              .recordScore('letters', s.rightCount);
      context.pushReplacement(
        '/results',
        extra: RoundResult(
          kind: 'letters',
          right: s.rightCount,
          answered: s.ratings.length,
          misses: s.misses,
          newlyKnown: s.newlyKnown,
          previousBest: previousBest,
        ),
      );
    }

    void next() {
      ref.read(audioProvider.notifier).stop();
      notifier.next();
      if (ref.read(letterQuizProvider).isComplete) finish();
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              onClose: () => leaveScreen(context),
              closeLabel: 'Quit to home',
              middle: state.isComplete
                  ? Text('Flashcards', style: context.palette.display(20))
                  : CountProgress(current: state.progress, total: state.total),
            ),
            Expanded(
              child: state.isComplete
                  ? _CompletionView(onRestart: notifier.restart)
                  : _CardView(state: state, onNext: next),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardView extends ConsumerWidget {
  final LetterQuizState state;
  final VoidCallback onNext;

  const _CardView({required this.state, required this.onNext});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final notifier = ref.read(letterQuizProvider.notifier);
    final letter = state.currentLetter!;
    final entry = NatoData.entries.firstWhere((e) => e.letter == letter);
    final rating = state.currentRating;

    final hero = PopShake(
      trigger: rating == null ? null : '$letter$rating',
      shake: rating == false,
      child: Telegram(
        child: Stack(
          children: [
            Align(
                alignment: Alignment.topLeft,
                child: RubberStamp('CARD ${state.progress}')),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 30),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        label: 'Letter $letter',
                        excludeSemantics: true,
                        child: Text(letter,
                            style: p
                                .display(150, color: p.primary)
                                .copyWith(height: 1)),
                      ),
                      const SizedBox(height: 6),
                      if (state.isRevealed) ...[
                        Semantics(
                          liveRegion: true,
                          label:
                              '${entry.word}, pronounced ${entry.pronunciation}',
                          excludeSemantics: true,
                          child: Column(
                            children: [
                              Text(entry.word, style: p.display(40)),
                              Text(entry.pronunciation,
                                  style: p.tape(18, color: p.muted)),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => ref
                              .read(audioProvider.notifier)
                              .toggle(entry.word),
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const Text('Hear it'),
                        ),
                      ] else
                        Text("What's the code word?",
                            style: p.body(16, color: p.muted)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    Widget check;
    if (state.isRevealed && rating == null) {
      check = Column(
        key: const ValueKey('ask'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Did you know it? (optional, builds your streak)',
            textAlign: TextAlign.center,
            style: p.body(14, color: p.muted, weight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SelfCheckButton(
                  label: 'Knew it',
                  icon: Icons.check,
                  onPressed: () => notifier.rate(knewIt: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SelfCheckButton(
                  label: 'Not yet',
                  icon: Icons.replay,
                  onPressed: () => notifier.rate(knewIt: false),
                ),
              ),
            ],
          ),
        ],
      );
    } else if (rating == true) {
      final nowKnown = state.newlyKnown.contains(letter);
      check = FeedbackBanner(
        key: const ValueKey('right'),
        right: true,
        title: 'Logged it!',
        message: nowKnown
            ? '$letter is now a known letter.'
            : 'One step closer to knowing $letter.',
      );
    } else if (rating == false) {
      check = FeedbackBanner(
        key: const ValueKey('wrong'),
        right: false,
        icon: Icons.replay_circle_filled,
        title: 'Not this time',
        message: '$letter is ${entry.word}. Practice it again soon.',
      );
    } else {
      check = const SizedBox.shrink(key: ValueKey('none'));
    }

    final buttons = Row(
      children: [
        Expanded(
          child: BigButton(
            label: 'Reveal',
            outlined: state.isRevealed,
            semanticLabel:
                state.isRevealed ? 'Answer revealed' : 'Reveal the code word',
            onPressed: state.isRevealed ? null : notifier.reveal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: BigButton(
            label: 'Next',
            // Once the answer is showing, Next is the thing to do.
            outlined: !state.isRevealed,
            icon: Icons.arrow_forward,
            iconAfter: true,
            semanticLabel: 'Next letter',
            onPressed: onNext,
          ),
        ),
      ],
    );

    final restart = TextButton.icon(
      onPressed: () {
        ref.read(audioProvider.notifier).stop();
        notifier.restart();
      },
      icon: const Icon(Icons.restart_alt, size: 20),
      label: const Text('Restart round'),
    );

    return Stack(
      children: [
        QuizLayout(
            hero: hero, middle: check, buttons: buttons, footer: restart),
        if (rating == true)
          Positioned.fill(child: Celebration(key: ValueKey('c$letter'))),
      ],
    );
  }
}

class _CompletionView extends StatelessWidget {
  final VoidCallback onRestart;

  const _CompletionView({required this.onRestart});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: PageWidth(
          maxWidth: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.check_circle_outline, size: 72, color: p.primary),
              const SizedBox(height: 16),
              Text('All 26!',
                  textAlign: TextAlign.center, style: p.display(44)),
              const SizedBox(height: 8),
              Text(
                'You went through the whole alphabet.',
                textAlign: TextAlign.center,
                style: p.body(16, color: p.muted),
              ),
              const SizedBox(height: 32),
              BigButton(label: 'Go again', onPressed: onRestart),
              const SizedBox(height: 10),
              BigButton(
                  label: 'Home',
                  outlined: true,
                  onPressed: () => leaveScreen(context)),
            ],
          ),
        ),
      ),
    );
  }
}
