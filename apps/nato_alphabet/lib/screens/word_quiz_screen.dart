import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../data/nato_alphabet.dart';
import '../providers/audio_provider.dart';
import '../providers/word_quiz_provider.dart';
import '../theme/notes_theme.dart';
import '../widgets/ui.dart';
import '../widgets/word_reveal_animation.dart';

class WordQuizScreen extends ConsumerWidget {
  const WordQuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final state = ref.watch(wordQuizProvider);
    final notifier = ref.read(wordQuizProvider.notifier);
    final word = state.currentWord;

    final hero = Telegram(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      // Full width, so the word sits in the middle of the card.
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Spell it out loud, in code',
                style: p.body(14, color: p.muted, weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Semantics(
              label: 'Word to spell: $word',
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child:
                    Text(word, style: p.tape(48, bold: true, letterSpacing: 6)),
              ),
            ),
            Text('${word.length} letters', style: p.body(13, color: p.muted)),
          ],
        ),
      ),
    );

    Widget check;
    if (state.isRevealed && state.checked == null) {
      check = Row(
        key: const ValueKey('ask'),
        children: [
          Expanded(
            child: SelfCheckButton(
              label: 'Got it all',
              icon: Icons.check,
              onPressed: () => notifier.check(gotItAll: true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SelfCheckButton(
              label: 'Missed some',
              icon: Icons.close,
              onPressed: () => notifier.check(gotItAll: false),
            ),
          ),
        ],
      );
    } else if (state.checked == true) {
      check = FeedbackBanner(
        key: const ValueKey('right'),
        right: true,
        title: 'Logged it!',
        message: state.isDaily
            ? "Today's word is done: ${word.length} letters, all correct."
            : '${word.length} letters, all correct.',
      );
    } else if (state.checked == false) {
      check = const FeedbackBanner(
        key: ValueKey('wrong'),
        right: false,
        title: 'Not this time',
        message: 'Read the spelling above once more, then try the next word.',
      );
    } else {
      check = const SizedBox.shrink(key: ValueKey('none'));
    }

    final buttons = Row(
      children: [
        Expanded(
          child: BigButton(
            label: 'Show me',
            outlined: state.isRevealed,
            semanticLabel: state.isRevealed
                ? 'Answer already shown'
                : 'Show the code-word spelling',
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
            semanticLabel: 'Next word',
            onPressed: () {
              ref.read(audioProvider.notifier).stop();
              notifier.next();
            },
          ),
        ),
      ],
    );

    final hearIt = TextButton.icon(
      onPressed: state.isRevealed
          ? () => ref
              .read(audioProvider.notifier)
              .playAll([for (final c in word.split('')) NatoData.lookup[c]!])
          : null,
      icon: const Icon(Icons.volume_up_outlined, size: 20),
      label: const Text('Hear the spelling'),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              onClose: () {
                ref.read(audioProvider.notifier).stop();
                leaveScreen(context);
              },
              closeLabel: 'Quit to home',
              middle: Text(
                state.isDaily ? "Today's word" : 'Word ${state.count}',
                style: p.display(20),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  PageWidth(
                    maxWidth: 560,
                    child: LayoutBuilder(builder: (context, c) {
                      // The animation stays in place from before the reveal,
                      // so it can play its lines in when Show me is tapped.
                      final reveal = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!state.isRevealed)
                            Padding(
                              key: const ValueKey('prompt'),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                "Say each letter's code word, then tap Show me to check.",
                                textAlign: TextAlign.center,
                                style: p.body(15, color: p.muted),
                              ),
                            ),
                          WordRevealAnimation(
                            key: ValueKey(word),
                            word: word,
                            isRevealed: state.isRevealed,
                          ),
                        ],
                      );
                      final below = [
                        const SizedBox(height: 10),
                        AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: check),
                        const SizedBox(height: 10),
                        buttons,
                        const SizedBox(height: 4),
                        Center(child: hearIt),
                      ];
                      const padding = EdgeInsets.fromLTRB(20, 8, 20, 12);
                      // With large text on a short screen the fixed parts
                      // leave no room for the spelling, so the whole page
                      // scrolls instead.
                      final scale = MediaQuery.textScalerOf(context).scale(1);
                      if (c.maxHeight < 480 * scale) {
                        return SingleChildScrollView(
                          padding: padding,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              hero,
                              const SizedBox(height: 10),
                              reveal,
                              ...below,
                            ],
                          ),
                        );
                      }
                      return Padding(
                        padding: padding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            hero,
                            const SizedBox(height: 10),
                            Expanded(
                              child: Align(
                                alignment: state.isRevealed
                                    ? Alignment.topCenter
                                    : Alignment.center,
                                child: SingleChildScrollView(child: reveal),
                              ),
                            ),
                            ...below,
                          ],
                        ),
                      );
                    }),
                  ),
                  if (state.checked == true)
                    Positioned.fill(
                        child: Celebration(key: ValueKey('c$word'))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
