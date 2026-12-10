import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/flag_history.dart';
import '../models/country.dart';
import '../providers/flashcard_provider.dart';
import '../theme/flags_theme.dart';
import '../widgets/celebration.dart';
import '../widgets/flag_facts.dart';
import '../widgets/ui.dart';

class FlashcardScreen extends ConsumerWidget {
  const FlashcardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final state = ref.watch(flashcardProvider);
    final notifier = ref.read(flashcardProvider.notifier);
    final history = ref.watch(flagHistoryProvider).value ?? const {};

    if (state.isComplete) return _DeckDone(state: state);

    final country = state.currentCountry;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageWidth(
              child: ScreenTopBar(
                onClose: () => context.go('/'),
                middle: Semantics(
                  label: 'Still practicing ${state.stillPracticing}, known ${state.knew}',
                  child: ExcludeSemantics(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 2,
                      children: [
                        Text(
                          p.isArcade
                              ? 'PRACTICING ${state.stillPracticing}'
                              : 'Still practicing: ${state.stillPracticing}',
                          style: p.isArcade ? p.eyebrow() : p.body(15, color: p.muted, weight: FontWeight.w600),
                        ),
                        Text(
                          p.isArcade ? 'KNOWN ${state.knew}' : 'Known: ${state.knew}',
                          style: p.isArcade
                              ? p.eyebrow(color: p.right)
                              : p.body(15, color: p.right, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                trailing: const [SizedBox(width: 48)],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560, maxHeight: 860),
                    child: _SwipeCard(
                      key: ValueKey('${country.isoCode}-${state.knew}-${state.queue.length}-${state.practiced.length}'),
                      onKnew: notifier.knewIt,
                      onPractice: notifier.practiceAgain,
                      child: _FlipCard(
                        revealed: state.isRevealed,
                        onFlip: notifier.flip,
                        front: _Front(country: country),
                        back: _Back(country: country, history: history[country.isoCode]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            PageWidth(
              maxWidth: 560,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  children: [
                    Text(
                      'Swipe left to practice again, right if you knew it',
                      textAlign: TextAlign.center,
                      style: p.body(13, color: p.muted),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: BigButton(
                            label: 'Practice again',
                            outlined: true,
                            color: p.secondary,
                            icon: Icons.arrow_back_rounded,
                            onPressed: notifier.practiceAgain,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BigButton(
                            label: 'Knew it',
                            icon: Icons.arrow_forward_rounded,
                            iconAfter: true,
                            onPressed: notifier.knewIt,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Follows a horizontal drag and, past a threshold, calls [onKnew] (right)
/// or [onPractice] (left).
class _SwipeCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onKnew;
  final VoidCallback onPractice;

  const _SwipeCard({super.key, required this.child, required this.onKnew, required this.onPractice});

  @override
  State<_SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<_SwipeCard> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return GestureDetector(
      onHorizontalDragUpdate: (d) => setState(() => _dx += d.delta.dx),
      onHorizontalDragEnd: (d) {
        final w = context.size?.width ?? 300;
        final v = d.primaryVelocity ?? 0;
        if (_dx > w * 0.3 || v > 900) {
          widget.onKnew();
        } else if (_dx < -w * 0.3 || v < -900) {
          widget.onPractice();
        } else {
          setState(() => _dx = 0);
        }
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: _dx == 0 && !reduce ? 200 : 0),
        transform: Matrix4.translationValues(_dx, 0, 0)..rotateZ(reduce ? 0 : _dx / 2000),
        transformAlignment: Alignment.bottomCenter,
        child: widget.child,
      ),
    );
  }
}

/// A card that turns over in 3D between [front] and [back].
class _FlipCard extends StatelessWidget {
  final bool revealed;
  final VoidCallback onFlip;
  final Widget front;
  final Widget back;

  const _FlipCard({required this.revealed, required this.onFlip, required this.front, required this.back});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduce = MediaQuery.of(context).disableAnimations;
    Widget face(Widget child) => Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.line, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.14),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        );

    return Stack(
      children: [
        // Two cards peeking out underneath, like a deck.
        for (final (a, y) in [(-0.05, 8.0), (0.03, 4.0)])
          Positioned.fill(
            child: Transform.translate(
              offset: Offset(0, y),
              child: Transform.rotate(
                angle: reduce ? 0 : a,
                child: Container(
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.line, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
        TweenAnimationBuilder<double>(
          tween: Tween(end: revealed ? 1 : 0),
          duration: Duration(milliseconds: reduce ? 0 : 520),
          curve: Curves.easeOutBack,
          builder: (context, t, _) {
            final angle = t.clamp(0.0, 1.0) * pi;
            final showBack = angle > pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(angle),
              child: showBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(pi),
                      child: face(back),
                    )
                  : face(Semantics(
                      button: true,
                      label: 'Flag card. Tap to see which country it is.',
                      child: InkWell(onTap: onFlip, child: front),
                    )),
            );
          },
        ),
      ],
    );
  }
}

class _Front extends StatelessWidget {
  final Country country;
  const _Front({required this.country});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LayoutBuilder(builder: (context, c) {
      final w = min(c.maxWidth - 48, 420.0);
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(p.isArcade ? 'WHERE IS THIS FROM?' : 'Where is this from?'.toUpperCase(),
                style: p.eyebrow()),
            const SizedBox(height: 20),
            Flexible(child: FittedBox(child: FramedFlag(isoCode: country.isoCode, width: w))),
            const SizedBox(height: 20),
            Text('Tap to flip', style: p.body(13, color: p.muted)),
          ],
        ),
      );
    });
  }
}

class _Back extends StatelessWidget {
  final Country country;
  final FlagHistory? history;
  const _Back({required this.country, required this.history});

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: FramedFlag(isoCode: country.isoCode, width: 120)),
            const SizedBox(height: 16),
            FlagFacts(country: country, history: history),
          ],
        ),
      ),
    );
  }
}

class _DeckDone extends StatelessWidget {
  final FlashcardState state;
  const _DeckDone({required this.state});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: PageWidth(
              maxWidth: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.style_outlined, size: 56, color: p.primary),
                  const SizedBox(height: 12),
                  Text(p.isArcade ? 'DECK CLEARED!' : 'Deck complete',
                      textAlign: TextAlign.center, style: p.display(28)),
                  const SizedBox(height: 8),
                  Text(
                    'You went through all ${state.total} flags and practiced ${state.practiced.length} of them again.',
                    textAlign: TextAlign.center,
                    style: p.body(15, color: p.muted),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: BigButton(label: 'Home', onPressed: () => context.go('/')),
                  ),
                ],
              ),
            ),
          ),
            ),
            // One celebration for getting through the whole deck.
            const Positioned.fill(child: Celebration()),
          ],
        ),
      ),
    );
  }
}
