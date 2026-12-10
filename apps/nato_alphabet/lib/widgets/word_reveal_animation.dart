import 'package:material_ui/material_ui.dart';

import '../data/nato_alphabet.dart';
import '../theme/notes_theme.dart';
import 'ui.dart';

/// Vertically stacked letter rows that slide in one by one, like teleprinter
/// lines, when [isRevealed] becomes true. Use [key: ValueKey(word)] in the
/// parent so state resets when the word changes.
class WordRevealAnimation extends StatefulWidget {
  final String word;
  final bool isRevealed;

  const WordRevealAnimation(
      {super.key, required this.word, required this.isRevealed});

  @override
  State<WordRevealAnimation> createState() => _WordRevealAnimationState();
}

class _WordRevealAnimationState extends State<WordRevealAnimation>
    with TickerProviderStateMixin {
  /// The gap between one line starting and the next.
  static const stagger = Duration(milliseconds: 90);

  late final List<AnimationController> _controllers = List.generate(
    widget.word.length,
    (_) => AnimationController(
        duration: const Duration(milliseconds: 320), vsync: this),
  );

  // Made once, not on every build, and released in dispose().
  late final List<CurvedAnimation> _fades = [
    for (final c in _controllers)
      CurvedAnimation(parent: c, curve: Curves.easeOut)
  ];
  late final List<CurvedAnimation> _bounces = [
    for (final c in _controllers)
      CurvedAnimation(parent: c, curve: Curves.easeOutBack)
  ];
  late final List<Animation<Offset>> _slides = [
    for (final b in _bounces)
      Tween<Offset>(begin: const Offset(0.25, 0), end: Offset.zero).animate(b)
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isRevealed) {
      for (final c in _controllers) {
        c.value = 1.0;
      }
    }
  }

  @override
  void didUpdateWidget(WordRevealAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRevealed && !oldWidget.isRevealed) _playReveal();
  }

  void _playReveal() {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    for (var i = 0; i < _controllers.length; i++) {
      if (reduceMotion) {
        _controllers[i].value = 1.0;
      } else {
        Future.delayed(stagger * i, () {
          if (mounted) _controllers[i].forward();
        });
      }
    }
  }

  @override
  void dispose() {
    for (final f in _fades) {
      f.dispose();
    }
    for (final b in _bounces) {
      b.dispose();
    }
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isRevealed) return const SizedBox.shrink();
    final p = context.palette;
    final letters = widget.word.split('');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(letters.length, (i) {
        final letter = letters[i];
        final entry = NatoData.entries.firstWhere(
          (e) => e.letter == letter,
          orElse: () => NatoData.entries.first,
        );
        return FadeTransition(
          opacity: _fades[i],
          child: SlideTransition(
            position: _slides[i],
            child: Semantics(
              label: '$letter for ${entry.word}',
              excludeSemantics: true,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.line, width: 1)),
                ),
                child: Row(
                  children: [
                    LetterBadge(letter, size: 40, solid: true),
                    const SizedBox(width: 12),
                    // One word never breaks across lines: it shrinks
                    // instead, at very large text sizes.
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child:
                            Text(entry.word, maxLines: 1, style: p.display(22)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        entry.pronunciation,
                        textAlign: TextAlign.end,
                        style: p.tape(13, color: p.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
