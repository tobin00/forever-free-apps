import 'package:material_ui/material_ui.dart';

import '../theme/flags_theme.dart';
import 'flag_widget.dart';

/// A rounded panel on the page background.
class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final bool glow;

  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.borderWidth = 1.5,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final border = borderColor ?? p.line;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(p.isArcade ? 20 : 16),
        border: Border.all(color: border, width: borderWidth),
        boxShadow: glow
            ? [BoxShadow(color: border.withValues(alpha: 0.28), blurRadius: 22)]
            : null,
      ),
      child: child,
    );
  }
}

/// A 48 px round icon button with a tooltip and a screen-reader label.
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      icon: Icon(icon),
      tooltip: label,
      onPressed: onPressed,
      color: p.ink,
      iconSize: 24,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      style: p.isArcade
          ? IconButton.styleFrom(
              backgroundColor: p.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            )
          : null,
    );
  }
}

/// The top row of a quiz or flashcard screen: close on the left, a title or
/// progress in the middle, optional extras on the right.
class ScreenTopBar extends StatelessWidget {
  final VoidCallback onClose;
  final Widget middle;
  final List<Widget> trailing;
  final String closeLabel;

  const ScreenTopBar({
    super.key,
    required this.onClose,
    required this.middle,
    this.trailing = const [],
    this.closeLabel = 'Back to home',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
      child: Row(
        children: [
          RoundIconButton(icon: Icons.close, label: closeLabel, onPressed: onClose),
          const SizedBox(width: 6),
          Expanded(child: middle),
          ...trailing,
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
  final Color? color;

  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
    this.iconAfter = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Text(
      p.isArcade ? label.toUpperCase() : label,
      textAlign: TextAlign.center,
      style: p.isArcade
          ? p.display(16, color: outlined ? (color ?? p.ink) : p.onPrimary)
          : p.body(16, weight: FontWeight.w700, color: outlined ? (color ?? p.primary) : p.onPrimary),
    );
    final children = <Widget>[
      if (icon != null && !iconAfter) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
      Flexible(child: text),
      if (icon != null && iconAfter) ...[const SizedBox(width: 8), Icon(icon, size: 20)],
    ];
    final content = Row(mainAxisSize: MainAxisSize.min, children: children);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(p.buttonRadius));
    const minSize = Size(64, 56);
    if (outlined) {
      final c = color ?? (p.isArcade ? p.ink : p.primary);
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: minSize,
          foregroundColor: c,
          side: BorderSide(color: p.isArcade && color == null ? p.line : c, width: 2),
          shape: shape,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: content,
      );
    }
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: minSize,
        backgroundColor: color ?? p.primary,
        foregroundColor: p.onPrimary,
        shape: shape,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: content,
    );
  }
}

/// A flag with a soft shadow and a hairline edge, so white flags show on
/// light backgrounds.
class FramedFlag extends StatelessWidget {
  final String isoCode;
  final double width;

  const FramedFlag({super.key, required this.isoCode, required this.width});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final r = width < 80 ? 4.0 : 8.0;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: p.line),
        boxShadow: width < 80
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.4 : 0.15),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: FlagWidget(
        isoCode: isoCode,
        height: width / 1.5,
        width: width,
        borderRadius: r,
      ),
    );
  }
}

/// A flag as a passport stamp: a dashed frame, slightly turned.
class FlagStamp extends StatelessWidget {
  final String isoCode;
  final String name;
  final double angle;
  final double width;

  const FlagStamp({
    super.key,
    required this.isoCode,
    required this.name,
    this.angle = 0,
    this.width = 40,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: name,
      child: Transform.rotate(
        angle: angle,
        child: CustomPaint(
          painter: _DashedBorder(p.isArcade ? p.highlight : p.line),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: FlagWidget(isoCode: isoCode, height: width / 1.5, width: width, borderRadius: 2),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  final Color color;
  _DashedBorder(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(3)));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// The page body, capped at a readable width and centered on tablets.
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
