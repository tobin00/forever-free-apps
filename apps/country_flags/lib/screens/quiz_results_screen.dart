import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/countries.dart';
import '../models/quiz_result.dart';
import '../theme/flags_theme.dart';
import '../widgets/celebration.dart';
import '../widgets/ui.dart';

class QuizResultsScreen extends ConsumerWidget {
  final QuizResult result;

  const QuizResultsScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final r = result;
    final pct = r.total > 0 ? (r.right / r.total * 100).round() : 0;
    final names = {for (final c in CountriesData.all) c.isoCode: c.name};
    final headline = pct >= 90
        ? 'Brilliant!'
        : pct >= 70
            ? 'Nicely done'
            : pct >= 50
                ? 'Good going'
                : 'Every miss teaches';

    final hero = Panel(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 20,
        runSpacing: 12,
        children: [
          _ScoreRing(right: r.right, total: r.total),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(p.isArcade ? r.title.toUpperCase() : r.title, style: p.eyebrow()),
                const SizedBox(height: 4),
                Text(p.isArcade ? headline.toUpperCase() : headline, style: p.display(24)),
                const SizedBox(height: 4),
                Text(
                  '${r.right} of ${r.total} right ($pct%)',
                  style: p.body(14, color: p.muted),
                ),
                if (p.isArcade && r.score > 0) ...[
                  const SizedBox(height: 6),
                  Text('${r.score} POINTS', style: p.display(18, color: p.right)),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    Widget stat(IconData icon, Color c, String value, String label) => Expanded(
          child: Panel(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Semantics(
              label: '$value $label',
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    Icon(icon, color: c),
                    const SizedBox(height: 2),
                    Text(value, style: p.display(24)),
                    Text(label, textAlign: TextAlign.center, style: p.body(12, color: p.muted)),
                  ],
                ),
              ),
            ),
          ),
        );

    final stats = Row(
      children: [
        stat(Icons.check_rounded, p.right, '${r.right}', 'Right'),
        const SizedBox(width: 10),
        stat(Icons.close_rounded, p.wrong, '${r.wrong}', 'Missed'),
        const SizedBox(width: 10),
        stat(Icons.local_fire_department_outlined, p.highlight, '${r.bestStreak}', 'Best run'),
      ],
    );

    final stamps = r.newStamps.isEmpty
        ? null
        : Panel(
            borderColor: p.highlight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.newStamps.length == 1
                      ? 'New stamp in your passport'
                      : '${r.newStamps.length} new stamps in your passport',
                  style: p.body(15, weight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final (i, iso) in r.newStamps.indexed)
                      FlagStamp(isoCode: iso, name: names[iso] ?? iso, angle: sin(i * 1.7) * 0.08, width: 48),
                  ],
                ),
              ],
            ),
          );

    final misses = r.misses.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('WORTH ANOTHER LOOK', style: p.eyebrow()),
              const SizedBox(height: 8),
              for (final m in r.misses)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      FramedFlag(isoCode: m.correctIso, width: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: names[m.correctIso] ?? m.correctIso,
                              style: p.body(14, weight: FontWeight.w700),
                            ),
                            TextSpan(
                              text: ' · you said ${names[m.pickedIso] ?? m.pickedIso}',
                              style: p.body(14, color: p.muted),
                            ),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );

    final doneTitle = r.finished
        ? (p.isArcade ? 'ROUND COMPLETE' : 'Journey complete')
        : (p.isArcade ? 'SO FAR' : 'Your progress so far');

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                PageWidth(
                  child: ScreenTopBar(
                    onClose: () => context.go('/'),
                    middle: Text(
                      doneTitle,
                      textAlign: TextAlign.center,
                      style: p.display(p.isArcade ? 18 : 22),
                    ),
                    trailing: const [SizedBox(width: 48)],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      PageWidth(
                        maxWidth: 560,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            hero,
                            if (!r.finished && r.againRoute != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                'Your place is saved. Pick Resume to carry on, now or next time.',
                                textAlign: TextAlign.center,
                                style: p.body(14, color: p.muted),
                              ),
                            ],
                            const SizedBox(height: 12),
                            stats,
                            if (stamps != null) ...[const SizedBox(height: 12), stamps],
                            if (misses != null) ...[const SizedBox(height: 18), misses],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                PageWidth(
                  maxWidth: 560,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: BigButton(
                            label: 'Home',
                            outlined: true,
                            onPressed: () => context.go('/'),
                          ),
                        ),
                        if (r.againRoute != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: r.finished
                                ? BigButton(
                                    label: 'Play again',
                                    onPressed: () {
                                      r.restart?.call(ref);
                                      context.go(r.againRoute!);
                                    },
                                  )
                                : BigButton(
                                    label: 'Resume',
                                    onPressed: () => context.go(r.againRoute!),
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // One celebration for reaching the end of a round.
            if (r.finished && r.right > 0)
              const Positioned.fill(child: Celebration()),
          ],
        ),
      ),
    );
  }
}

/// The share of right answers as a ring with the score inside.
class _ScoreRing extends StatelessWidget {
  final int right;
  final int total;
  const _ScoreRing({required this.right, required this.total});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fraction = total == 0 ? 0.0 : right / total;
    final reduce = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: '$right of $total right',
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduce ? fraction : 0, end: fraction),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => SizedBox(
            width: 140,
            height: 140,
            child: CustomPaint(
              painter: _RingPainter(v, p.line, p.isArcade ? p.right : p.primary),
              child: Center(
                child: Text('$right/$total', style: p.display(32)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final Color track;
  final Color fill;
  _RingPainter(this.v, this.track, this.fill);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(8);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * pi, false, paint..color = track);
    if (v > 0) canvas.drawArc(rect, -pi / 2, 2 * pi * v, false, paint..color = fill);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.v != v || old.fill != fill || old.track != track;
}
