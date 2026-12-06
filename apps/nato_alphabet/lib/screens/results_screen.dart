import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../app.dart';
import '../data/nato_alphabet.dart';
import '../models/round_result.dart';
import '../providers/letter_quiz_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/voice_quiz_provider.dart';
import '../theme/notes_theme.dart';
import '../widgets/ui.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];

/// The headline for a round, from how it went.
String resultHeadline(RoundResult r) {
  if (r.answered == 0) return 'All 26 cards seen.';
  final share = r.right / r.answered;
  if (share >= 0.9) return 'Loud and clear.';
  if (share >= 0.6) return 'Coming through.';
  return 'Static on the line.';
}

class ResultsScreen extends ConsumerStatefulWidget {
  final RoundResult result;

  const ResultsScreen({super.key, required this.result});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  final _cardKey = GlobalKey();
  final _shareButtonKey = GlobalKey();
  bool _sharing = false;

  RoundResult get r => widget.result;

  void _goAgain() {
    if (r.kind == 'voice') {
      ref.read(voiceQuizProvider.notifier).restart();
    } else {
      ref.read(letterQuizProvider.notifier).restart();
    }
    context.pushReplacement(r.againRoute);
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) return;
      // The iPad share sheet needs to know where to point from.
      final box =
          _shareButtonKey.currentContext?.findRenderObject() as RenderBox?;
      final origin =
          box == null ? null : box.localToGlobal(Offset.zero) & box.size;
      await SharePlus.instance.share(ShareParams(
        files: [
          XFile.fromData(bytes.buffer.asUint8List(),
              mimeType: 'image/png', name: 'say-the-alphabet.png')
        ],
        text:
            'I practised the NATO alphabet with $appName, a free app with no ads.',
        sharePositionOrigin: origin,
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Sharing is not available right now.')));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = ref.watch(progressProvider);
    final now = clock();
    final streak = progress.currentDayStreak(now);

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
            header: true, child: Text(resultHeadline(r), style: p.display(30))),
        const SizedBox(height: 6),
        Text(_subline(), style: p.body(15, color: p.muted)),
      ],
    );
    final summary = r.answered == 0
        ? words
        : LayoutBuilder(builder: (context, c) {
            // The ring sits beside the words while there is room for the
            // headline's longest word; with large text it goes on top, so
            // no word has to break.
            final scale = MediaQuery.textScalerOf(context).scale(30) / 30;
            if (c.maxWidth - 136 < 150 * scale) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ScoreRing(right: r.right, total: r.answered),
                  const SizedBox(height: 12),
                  words,
                ],
              );
            }
            return Row(
              children: [
                _ScoreRing(right: r.right, total: r.answered),
                const SizedBox(width: 16),
                Expanded(child: words),
              ],
            );
          });

    final stats = LayoutBuilder(builder: (context, c) {
      final items = [
        _Stat(
            value: '$streak',
            label: 'day streak',
            icon: Icons.local_fire_department_outlined),
        _Stat(value: '+${r.newlyKnown.length}', label: 'new letters known'),
        _Stat(value: '${progress.knownCount}/26', label: 'letters known'),
      ];
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      if (c.maxWidth / scale < 300) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in items)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: s)
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: items[i]),
            ],
          ],
        ),
      );
    });

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            PageWidth(
              maxWidth: 560,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      RoundIconButton(
                          icon: Icons.close,
                          label: 'Close and go home',
                          onPressed: () => context.go('/')),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text(
                              r.kind == 'voice'
                                  ? 'VOICE ROUND COMPLETE'
                                  : 'ROUND COMPLETE',
                              style: p.eyebrow())),
                    ],
                  ),
                  const SizedBox(height: 8),
                  summary,
                  const SizedBox(height: 18),
                  stats,
                  if (r.newlyKnown.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text('NEWLY KNOWN', style: p.eyebrow()),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final l in r.newlyKnown)
                          LetterBadge(l, size: 44, solid: true)
                      ],
                    ),
                  ],
                  if (r.misses.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text('PRACTISE THESE NEXT', style: p.eyebrow()),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final l in r.misses) _MissChip(letter: l)
                      ],
                    ),
                  ],
                  if (r.answered == 0 && r.kind == 'letters') ...[
                    const SizedBox(height: 18),
                    Panel(
                      child: Text(
                        'Tip: after you reveal a card, tap “Knew it” or “Not yet”. It builds your streak and your known letters, and gives you a score here.',
                        style: p.body(14),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Text('SHARE CARD', style: p.eyebrow()),
                  const SizedBox(height: 8),
                  Center(
                    child: RepaintBoundary(
                      key: _cardKey,
                      child: _ShareCard(
                          result: r,
                          streak: streak,
                          known: progress.knownCount,
                          date: now),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Made on your phone. Nothing is uploaded.',
                    textAlign: TextAlign.center,
                    style: p.body(13, color: p.muted),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: BigButton(
                          key: _shareButtonKey,
                          label: 'Share',
                          outlined: true,
                          icon: Icons.ios_share,
                          onPressed: _sharing ? null : _share,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: BigButton(
                              label: 'Go again', onPressed: _goAgain)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Center(
                      child: TextButton(
                          onPressed: () => context.go('/'),
                          child: const Text('Back to home'))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _subline() {
    if (r.answered == 0) return 'You went through the whole alphabet.';
    if (r.isNewBest) {
      return '${r.right} right, your best round yet (the last best was ${r.previousBest}).';
    }
    final skipped = r.cards - r.answered;
    final what = r.kind == 'voice' ? 'said right' : 'known';
    return skipped > 0
        ? '${r.right} of ${r.answered} $what, $skipped skipped.'
        : '${r.right} of ${r.answered} $what.';
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;

  const _Stat({required this.value, required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Panel(
      padding: const EdgeInsets.all(12),
      child: Semantics(
        label: '$value $label',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: p.highlight, size: 22),
                  const SizedBox(width: 2)
                ],
                Flexible(child: Text(value, style: p.display(24))),
              ],
            ),
            Text(label, style: p.body(13, color: p.muted, height: 1.25)),
          ],
        ),
      ),
    );
  }
}

class _MissChip extends StatelessWidget {
  final String letter;
  const _MissChip({required this.letter});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final word = NatoData.lookup[letter] ?? '';
    return Semantics(
      label: '$letter, $word',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: p.line, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(letter, style: p.display(18, color: p.wrong)),
            const SizedBox(width: 6),
            Text(word, style: p.tape(15)),
          ],
        ),
      ),
    );
  }
}

/// The share of right answers as a ring with the score inside. Draws itself
/// in, unless the system asks for reduced motion.
class _ScoreRing extends StatelessWidget {
  final int right;
  final int total;

  const _ScoreRing({required this.right, required this.total});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final target = total == 0 ? 0.0 : right / total;
    final still = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: 'Score: $right of $total',
      excludeSemantics: true,
      child: SizedBox(
        width: 120,
        height: 120,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? target : 0, end: target),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => CustomPaint(
            painter: _RingPainter(v, p.line, p.primary),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$right', style: p.display(34).copyWith(height: 1)),
                      Text('of $total', style: p.body(13, color: p.muted)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color track;
  final Color fill;

  _RingPainter(this.value, this.track, this.fill);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(
        arcRect,
        0,
        2 * pi,
        false,
        Paint()
          ..color = track
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke);
    if (value > 0) {
      canvas.drawArc(
          arcRect,
          -pi / 2,
          2 * pi * value,
          false,
          Paint()
            ..color = fill
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = stroke);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.fill != fill || old.track != track;
}

/// The picture that is shared: a logbook page in the light Field Notes
/// colours, the same in light and dark mode. Its text ignores the system text
/// size so the picture always fits together.
class _ShareCard extends StatelessWidget {
  final RoundResult result;
  final int streak;
  final int known;
  final DateTime date;

  const _ShareCard(
      {required this.result,
      required this.streak,
      required this.known,
      required this.date});

  @override
  Widget build(BuildContext context) {
    const p = NotesPalette.light;
    final headline = result.answered == 0
        ? 'All 26 letters, A to Z'
        : '${result.right} of ${result.answered}, ${resultHeadline(result).toLowerCase().replaceAll('.', '')}';
    final kind = result.kind == 'voice' ? 'VOICE ROUND' : 'FLASHCARDS';
    return MediaQuery.withNoTextScaling(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Theme(
          data: buildNotesTheme(Brightness.light),
          child: Container(
            color: p.bg,
            padding: const EdgeInsets.all(12),
            child: Telegram(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'LOGBOOK · ${date.day} ${_months[date.month - 1].toUpperCase()} ${date.year}',
                          style: p.tape(12,
                              color: p.accent, bold: true, letterSpacing: 1.6),
                        ),
                      ),
                      RubberStamp(kind, color: p.primary, angle: 0.08),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(headline, style: p.display(28)),
                  const SizedBox(height: 8),
                  Text('SIERRA · ALFA · YANKEE',
                      style: p.tape(15, bold: true, letterSpacing: 1.2)),
                  const SizedBox(height: 4),
                  Text(
                    '${streak == 0 ? 'First day' : '$streak-day streak'} · $known of 26 letters known',
                    style: p.body(13, color: p.muted),
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: p.line),
                  const SizedBox(height: 10),
                  Text('$appName · free, no ads, offline',
                      style:
                          p.body(12, color: p.muted, weight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
