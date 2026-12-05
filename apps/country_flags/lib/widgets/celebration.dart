import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/flags_theme.dart';

/// A short burst for a right answer: falling confetti in Atlas, rays from the
/// centre in Arcade. Draws nothing when the system asks for reduced motion.
/// Give it a new [key] to play it again.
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
    if (!MediaQuery.of(context).disableAnimations && !_c.isAnimating) {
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
    if (MediaQuery.of(context).disableAnimations) return const SizedBox.shrink();
    final p = context.palette;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _BurstPainter(_c.value, p, _seed),
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final double t;
  final FlagsPalette p;
  final int seed;

  _BurstPainter(this.t, this.p, this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rng = Random(seed);
    final colours = p.regions.values.toList();
    final paint = Paint();
    if (p.isArcade) {
      final centre = Offset(size.width / 2, size.height * 0.42);
      final e = Curves.easeOutCubic.transform(t);
      for (var i = 0; i < 18; i++) {
        final a = i / 18 * 2 * pi + rng.nextDouble() * 0.2;
        final d = 30 + e * (140 + rng.nextDouble() * 80);
        paint.color = colours[i % colours.length].withValues(alpha: 1 - t);
        final o = centre + Offset(cos(a), sin(a)) * d;
        canvas.save();
        canvas.translate(o.dx, o.dy);
        canvas.rotate(a + t * 3);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(-5, -5, 10, 10), const Radius.circular(2)),
          paint,
        );
        canvas.restore();
      }
    } else {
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
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t || old.p != p;
}
