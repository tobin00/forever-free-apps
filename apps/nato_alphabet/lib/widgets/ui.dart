import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/progress_provider.dart';
import '../theme/notes_theme.dart';

/// A rounded paper card on the page background.
class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(p.radius),
        border: Border.all(color: borderColor ?? p.line, width: 1.5),
      ),
      child: child,
    );
  }
}

/// A telegram slip: a paper card with a red-and-teal airmail edge along the
/// top. The letter flashcards, word cards and voice cards sit on one.
class Telegram extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const Telegram({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(18, 26, 18, 20),
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 8,
              child: ExcludeSemantics(
                  child:
                      CustomPaint(painter: _AirmailEdge(p.accent, p.primary))),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _AirmailEdge extends CustomPainter {
  final Color a;
  final Color b;
  _AirmailEdge(this.a, this.b);

  @override
  void paint(Canvas canvas, Size size) {
    final pa = Paint()..color = a;
    final pb = Paint()..color = b;
    var x = -6.0;
    var i = 0;
    while (x < size.width) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + 6, 0)
        ..lineTo(x + 20, 0)
        ..lineTo(x + 14, size.height)
        ..close();
      canvas.drawPath(path, i.isEven ? pa : pb);
      x += 22;
      i++;
    }
  }

  @override
  bool shouldRepaint(_AirmailEdge old) => old.a != a || old.b != b;
}

/// A rubber stamp: Courier capitals in a turned box.
class RubberStamp extends StatelessWidget {
  final String text;
  final Color? color;
  final double angle;

  const RubberStamp(this.text, {super.key, this.color, this.angle = -0.1});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final c = color ?? p.accent;
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          border: Border.all(color: c, width: 2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(text,
            style: p.tape(12, color: c, bold: true, letterSpacing: 1.6)),
      ),
    );
  }
}

/// A 48 px icon button with a tooltip and a screen-reader label.
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      icon: Icon(icon),
      tooltip: label,
      onPressed: onPressed,
      color: color ?? p.ink,
      iconSize: 24,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    );
  }
}

/// The day streak as a small flame and number.
class StreakChip extends ConsumerWidget {
  const StreakChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final streak = ref.watch(progressProvider).currentDayStreak(clock());
    return Semantics(
      label: '$streak-day streak',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department_outlined,
                size: 20, color: p.highlight),
            const SizedBox(width: 2),
            Text('$streak', style: p.body(15, weight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// A thin progress bar with the count above it ("14 of 26").
class CountProgress extends StatelessWidget {
  final int current;
  final int total;
  final String noun;

  const CountProgress(
      {super.key,
      required this.current,
      required this.total,
      this.noun = 'letters'});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: '$current of $total $noun',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$current of $total',
              style: p.body(14, color: p.muted, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : current / total,
              minHeight: 8,
              backgroundColor: p.line,
              color: p.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// The top row of a quiz screen: close on the left, progress or a title in
/// the middle, the streak on the right.
class ScreenTopBar extends StatelessWidget {
  final VoidCallback onClose;
  final Widget middle;
  final String closeLabel;
  final IconData closeIcon;
  final bool showStreak;

  const ScreenTopBar({
    super.key,
    required this.onClose,
    required this.middle,
    this.closeLabel = 'Back to home',
    this.closeIcon = Icons.close,
    this.showStreak = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      child: Row(
        children: [
          RoundIconButton(
              icon: closeIcon, label: closeLabel, onPressed: onClose),
          const SizedBox(width: 6),
          Expanded(child: middle),
          if (showStreak) ...[const SizedBox(width: 10), const StreakChip()],
        ],
      ),
    );
  }
}

/// The main button at the bottom of a screen. [outlined] for the second
/// choice.
class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  final bool iconAfter;
  final String? semanticLabel;

  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
    this.iconAfter = false,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: p.body(16,
          weight: FontWeight.w700,
          color: onPressed == null
              ? p.muted
              : outlined
                  ? p.primary
                  : p.onPrimary),
    );
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null && !iconAfter) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8)
        ],
        Flexible(child: text),
        if (icon != null && iconAfter) ...[
          const SizedBox(width: 8),
          Icon(icon, size: 20)
        ],
      ],
    );
    final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(p.buttonRadius));
    const minSize = Size(64, 56);
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    final button = outlined
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: minSize,
              foregroundColor: p.primary,
              side: BorderSide(
                  color: onPressed == null ? p.line : p.primary, width: 2),
              shape: shape,
              padding: padding,
            ),
            child: content,
          )
        : FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              minimumSize: minSize,
              backgroundColor: p.primary,
              foregroundColor: p.onPrimary,
              disabledBackgroundColor: p.surface2,
              disabledForegroundColor: p.muted,
              shape: shape,
              padding: padding,
            ),
            child: content,
          );
    if (semanticLabel == null) return button;
    return Semantics(
        label: semanticLabel,
        button: true,
        excludeSemantics: true,
        child: button);
  }
}

/// An optional self-check after a reveal ("Knew it" / "Not yet").
class SelfCheckButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const SelfCheckButton(
      {super.key,
      required this.label,
      required this.icon,
      required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, textAlign: TextAlign.center),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: p.ink,
        backgroundColor: p.surface,
        side: BorderSide(color: p.line, width: 1.5),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(p.buttonRadius)),
        textStyle: p.body(15, weight: FontWeight.w700),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

/// Right or wrong, said with an icon and words as well as colour. Read out
/// by screen readers as soon as it appears.
class FeedbackBanner extends StatelessWidget {
  final bool right;
  final String title;
  final String message;
  final IconData? icon;
  final Color? colorOverride;

  const FeedbackBanner({
    super.key,
    required this.right,
    required this.title,
    required this.message,
    this.icon,
    this.colorOverride,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final c = colorOverride ?? (right ? p.right : p.wrong);
    return Semantics(
      liveRegion: true,
      label: '$title. $message',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: p.tint(c),
          borderRadius: BorderRadius.circular(p.radius),
          border: Border.all(color: c.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? (right ? Icons.check_circle : Icons.cancel),
                color: c, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: p.body(16, weight: FontWeight.w700, color: c)),
                  const SizedBox(height: 2),
                  Text(message, style: p.body(14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A letter in a rounded square, teal on a light wash.
class LetterBadge extends StatelessWidget {
  final String letter;
  final double size;
  final bool solid;

  const LetterBadge(this.letter,
      {super.key, this.size = 48, this.solid = false});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: solid
            ? p.primary
            : p.primary.withValues(alpha: p.isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Text(
        letter,
        style: p.display(size * 0.52, color: solid ? p.onPrimary : p.primary),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}

/// The page body, capped at a readable width and centred on tablets.
class PageWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const PageWidth({super.key, required this.child, this.maxWidth = 640});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

/// A short shower of paper confetti for a right answer. Draws nothing when
/// the system asks for reduced motion. Give it a new [key] to play it again.
class Celebration extends StatefulWidget {
  const Celebration({super.key});

  @override
  State<Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<Celebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  final _seed = Random().nextInt(1 << 20);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.of(context).disableAnimations &&
        !_c.isAnimating &&
        _c.value == 0) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return const SizedBox.shrink();
    }
    final p = context.palette;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(
                _c.value, [p.primary, p.accent, p.highlight, p.right], _seed),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  final List<Color> colours;
  final int seed;

  _ConfettiPainter(this.t, this.colours, this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rng = Random(seed);
    final paint = Paint();
    for (var i = 0; i < 26; i++) {
      final x = rng.nextDouble() * size.width;
      final delay = rng.nextDouble() * 0.3;
      final local = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final y = -20 + Curves.easeIn.transform(local) * (size.height + 40);
      paint.color = colours[i % colours.length]
          .withValues(alpha: local > 0.85 ? (1 - local) / 0.15 : 1);
      canvas.save();
      canvas.translate(x + sin(local * 8 + i) * 12, y);
      canvas.rotate(local * 10 + i);
      canvas.drawRect(Rect.fromLTWH(-3, -5, 6 + (i % 3) * 2, 10), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// Plays a short pop (scale up, then settle) whenever [trigger] changes, and
/// a shake when [shake] is set. Still when the system asks for reduced motion.
class PopShake extends StatefulWidget {
  final Widget child;
  final Object? trigger;
  final bool shake;

  const PopShake(
      {super.key,
      required this.child,
      required this.trigger,
      this.shake = false});

  @override
  State<PopShake> createState() => _PopShakeState();
}

class _PopShakeState extends State<PopShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void didUpdateWidget(PopShake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger &&
        widget.trigger != null &&
        !MediaQuery.of(context).disableAnimations) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        if (t == 0 || t == 1) return child!;
        if (widget.shake) {
          final dx = sin(t * pi * 5) * 8 * (1 - t);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        }
        final s = 1 + sin(t * pi) * 0.06;
        return Transform.scale(scale: s, child: child);
      },
    );
  }
}

/// The quiz screens' shared layout: a card that takes the spare height (its
/// contents shrink to fit), then the feedback, the buttons and a footer link.
/// On very short screens the whole column scrolls instead.
class QuizLayout extends StatelessWidget {
  final Widget hero;
  final Widget middle;
  final Widget buttons;
  final Widget footer;

  const QuizLayout(
      {super.key,
      required this.hero,
      required this.middle,
      required this.buttons,
      required this.footer});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final parts = [
        const SizedBox(height: 12),
        AnimatedSwitcher(
            duration: const Duration(milliseconds: 200), child: middle),
        const SizedBox(height: 12),
        buttons,
        const SizedBox(height: 4),
        Center(child: footer),
      ];
      final body = c.maxHeight < 420
          ? SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [SizedBox(height: 240, child: hero), ...parts],
              ),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [Expanded(child: hero), ...parts],
              ),
            );
      return PageWidth(maxWidth: 560, child: body);
    });
  }
}
