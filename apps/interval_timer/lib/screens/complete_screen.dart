import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';
import 'package:share_plus/share_plus.dart';

import '../models/workout.dart';
import '../theme/timer_theme.dart';
import '../widgets/field_widgets.dart';
import 'run_screen.dart';

/// Work and rest time actually done in the first [elapsed] seconds.
({int work, int rest, int rounds}) workoutTotals(Workout w, int elapsed) {
  var work = 0, rest = 0, rounds = 0;
  for (final s in buildSegments(work: w.work, rest: w.rest, total: w.totalSeconds)) {
    if (s.start >= elapsed) break;
    final done = (elapsed.clamp(s.start, s.end)) - s.start;
    if (s.phase == Phase.work) {
      work += done;
      rounds++;
    } else {
      rest += done;
    }
  }
  return (work: work, rest: rest, rounds: rounds);
}

/// The summary after a workout, with a share card made on the phone.
class CompleteScreen extends StatefulWidget {
  final Workout workout;
  final int elapsed;
  const CompleteScreen({super.key, required this.workout, required this.elapsed});

  @override
  State<CompleteScreen> createState() => _CompleteScreenState();
}

class _CompleteScreenState extends State<CompleteScreen> {
  final _cardKey = GlobalKey();
  final _shareKey = GlobalKey();
  bool _sharing = false;

  bool get _finished => widget.elapsed >= widget.workout.totalSeconds;

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) return;
      final box = _shareKey.currentContext?.findRenderObject() as RenderBox?;
      final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(bytes.buffer.asUint8List(), mimeType: 'image/png', name: 'interval-timer.png')],
        text: 'I finished ${widget.workout.name} with Interval Timer, a free app with no ads.',
        sharePositionOrigin: origin,
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Sharing is not available right now.')));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    final w = widget.workout;
    final t = workoutTotals(w, widget.elapsed);
    final now = DateTime.now();
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    final date = '${now.day} ${months[now.month - 1]}';

    Widget stat(Widget top, String caption) => Expanded(
          child: FieldCard(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              top,
              const SizedBox(height: 2),
              Text(caption, style: p.body(13, color: p.muted)),
            ]),
          ),
        );

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(children: [
                IconButton(
                  tooltip: 'Close and go to the builder',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 6),
                Text(_finished ? 'WORKOUT COMPLETE' : 'WORKOUT ENDED', style: p.label()),
              ]),
              const SizedBox(height: 12),
              Align(alignment: Alignment.centerLeft, child: Stamp(_finished ? 'DONE · $date' : 'ENDED · $date', size: 24)),
              const SizedBox(height: 16),
              Semantics(header: true, child: Text(_finished ? 'Well run.' : 'Good effort.', style: p.display(40))),
              Text(w.name, style: p.body(16, color: p.muted)),
              const SizedBox(height: 14),
              Row(children: [
                stat(Text(formatClock(widget.elapsed), style: p.display(32)), 'total time'),
                const SizedBox(width: 10),
                stat(Text('${t.rounds}', style: p.display(32)), t.rounds == 1 ? 'round' : 'rounds'),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                stat(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const PhaseTag(Phase.work),
                  const SizedBox(height: 4),
                  Text(formatClock(t.work), style: p.display(28)),
                ]), 'working'),
                const SizedBox(width: 10),
                stat(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const PhaseTag(Phase.rest),
                  const SizedBox(height: 4),
                  Text(formatClock(t.rest), style: p.display(28)),
                ]), 'resting'),
              ]),
              const SizedBox(height: 18),
              Text('SHARE CARD', style: p.label()),
              const SizedBox(height: 8),
              RepaintBoundary(
                key: _cardKey,
                child: _ShareCard(workout: w, elapsed: widget.elapsed, rounds: t.rounds, date: date, finished: _finished),
              ),
              const SizedBox(height: 6),
              Text('Made on your phone. Nothing is uploaded.', style: p.body(13, color: p.muted)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton.icon(
                      key: _shareKey,
                      onPressed: _sharing ? null : _share,
                      icon: const Icon(Icons.ios_share_rounded),
                      label: const Text('Share'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                        builder: (_) => RunScreen(workout: w),
                        fullscreenDialog: true,
                      )),
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Do it again'),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to the builder'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Always drawn in the light paper colours so the shared picture looks the
/// same in light and dark mode.
class _ShareCard extends StatelessWidget {
  final Workout workout;
  final int elapsed;
  final int rounds;
  final String date;
  final bool finished;
  const _ShareCard({
    required this.workout,
    required this.elapsed,
    required this.rounds,
    required this.date,
    required this.finished,
  });

  @override
  Widget build(BuildContext context) {
    const p = FieldPalette.light;
    return Theme(
      data: buildFieldTheme(Brightness.light),
      child: Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const AirmailEdge(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('TRAINING LOG · $date', style: p.label(color: p.work))),
                Stamp(finished ? 'DONE' : 'ENDED', size: 13),
              ]),
              const SizedBox(height: 6),
              Text('${workout.name}, ${formatClock(elapsed)}', style: p.display(28, color: p.ink)),
              const SizedBox(height: 4),
              Text(
                '$rounds ${rounds == 1 ? 'ROUND' : 'ROUNDS'} · ${formatClock(workout.work)} WORK / ${formatClock(workout.rest)} REST',
                style: p.display(14, color: p.ink).copyWith(letterSpacing: 0.6),
              ),
              const SizedBox(height: 6),
              Text('Interval Timer · free, no ads', style: p.body(12, color: p.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}
