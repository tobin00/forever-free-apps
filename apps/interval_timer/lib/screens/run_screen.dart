import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../audio/beeper.dart';
import '../engine/timer_session.dart';
import '../models/workout.dart';
import '../providers/app_providers.dart';
import '../theme/timer_theme.dart';
import '../widgets/field_widgets.dart';
import 'complete_screen.dart';

/// Plays the countdown beeps. Swappable in tests.
abstract class CuePlayer {
  Future<void> prepare(BeepSound sound, double volume);
  Future<void> beep({required bool isFinal});
  Future<void> dispose();
}

class _BeeperCuePlayer implements CuePlayer {
  final _b = Beeper();
  @override
  Future<void> prepare(BeepSound sound, double volume) => _b.prepare(sound, volume);
  @override
  Future<void> beep({required bool isFinal}) => _b.beep(isFinal: isFinal);
  @override
  Future<void> dispose() => _b.dispose();
}

final cuePlayerFactoryProvider = Provider<CuePlayer Function()>((ref) => _BeeperCuePlayer.new);

/// Keeps the screen on during a workout. Swappable in tests.
final wakeLockProvider = Provider<Future<void> Function(bool on)>(
  (ref) => (on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (_) {
      // Not fatal: the timer is still correct, the screen may just dim.
    }
  },
);

/// The monotonic clock a workout reads its time from. Swappable in tests and
/// in the store screenshot run, which set the time directly.
final runClockProvider = Provider<Duration Function()>((ref) {
  final watch = Stopwatch()..start();
  return () => watch.elapsed;
});

/// What each phase says. Work and Rest differ in colour, icon and words.
String phaseWord(Phase p) => p == Phase.work ? 'Work' : 'Rest';
String phaseSub(Phase p) => p == Phase.work ? 'Keep going' : 'Catch your breath';

class RunScreen extends ConsumerStatefulWidget {
  final Workout workout;
  const RunScreen({super.key, required this.workout});

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final TimerSession _session = TimerSession(widget.workout, now: ref.read(runClockProvider));
  late final Ticker _ticker = createTicker(_onTick);
  late final CuePlayer _cues = ref.read(cuePlayerFactoryProvider)();
  late final _wakeLock = ref.read(wakeLockProvider);
  late TimerSnapshot _snap = _session.snapshot();
  bool _finished = false;

  void _wake(bool on) {
    if (!on || ref.read(settingsProvider).keepAwake) _wakeLock(on);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final s = ref.read(settingsProvider);
    _cues.prepare(s.sound, s.effectiveVolume).catchError((_) {});
    _session.start();
    _ticker.start();
    _wake(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _cues.dispose();
    _wakeLock(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _session.isRunning) _wake(true);
  }

  void _onTick(Duration _) {
    final muted = ref.read(settingsProvider).muted;
    for (final cue in _session.takeDueCues()) {
      if (!muted) _cues.beep(isFinal: cue.isFinal).catchError((_) {});
    }
    final snap = _session.snapshot();
    setState(() => _snap = snap);
    if (snap.isDone) _finish();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _ticker.stop();
    _session.pause();
    _wake(false);
    _showSummary(_session.elapsed);
  }

  void _showSummary(double elapsed) {
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => CompleteScreen(workout: widget.workout, elapsed: elapsed.round()),
    ));
  }

  void _togglePause() {
    setState(() {
      if (_session.isRunning) {
        _session.pause();
        _ticker.stop();
        _wake(false);
      } else {
        _session.start();
        _ticker.start();
        _wake(true);
      }
    });
  }

  Future<void> _toggleMute() async {
    final n = ref.read(settingsProvider.notifier);
    final s = ref.read(settingsProvider);
    await n.update(s.copyWith(muted: !s.muted));
  }

  Future<void> _end() async {
    if (_finished) return;
    final wasRunning = _session.isRunning;
    if (wasRunning) _togglePause();
    final p = context.field;
    final round = _roundOf(_snap);
    final end = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('End this workout?', style: p.display(26)),
            const SizedBox(height: 6),
            Text('You are in round $round of ${widget.workout.rounds}. The time so far still counts in your summary.',
                style: p.body(15, color: p.muted)),
            const SizedBox(height: 16),
            SizedBox(
              height: 64,
              child: FilledButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Keep going')),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 64,
              child: OutlinedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('End and see summary')),
            ),
          ]),
        ),
      ),
    );
    if (!mounted) return;
    if (end == true) {
      _finished = true;
      _wake(false);
      _showSummary(_session.elapsed);
    } else if (wasRunning) {
      _togglePause();
    }
  }

  int _roundOf(TimerSnapshot s) {
    final c = widget.workout.cycle;
    if (c <= 0) return 1;
    return (s.segment.start ~/ c + 1).clamp(1, widget.workout.rounds);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final p = context.field;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final snap = _snap;
    final phase = snap.segment.phase;
    final paused = !_session.isRunning && !_finished;
    final accent = p.phase(phase);
    final round = _roundOf(snap);

    // What comes after this phase.
    final segs = _session.segments;
    final i = segs.indexOf(snap.segment);
    final next = i >= 0 && i + 1 < segs.length ? segs[i + 1] : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _end();
      },
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
        color: p.tint(phase),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(children: [
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(widget.workout.name, overflow: TextOverflow.ellipsis, style: p.display(18)),
                      Text('${widget.workout.rounds} rounds · ${formatClock(widget.workout.work)} / ${formatClock(widget.workout.rest)}',
                          style: p.body(14, color: p.muted)),
                    ]),
                  ),
                  IconButton(
                    tooltip: settings.muted ? 'Turn the beeps on' : 'Mute the beeps',
                    onPressed: _toggleMute,
                    icon: Icon(settings.muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
                    style: IconButton.styleFrom(side: BorderSide(color: p.ink, width: 1.5)),
                  ),
                ]),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Column(children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(phaseIcon(phase), size: 40, color: accent),
                      const SizedBox(width: 8),
                      Text(phaseWord(phase), style: p.display(44, color: accent, height: 1)),
                    ]),
                    Text(phaseSub(phase), style: p.display(17, color: p.ink.withValues(alpha: 0.85))),
                  ]),
                ),
                Expanded(
                  child: Center(
                    child: _Dial(
                      snap: snap,
                      style: settings.style,
                      paused: paused,
                      reduceMotion: reduceMotion,
                      round: round,
                      rounds: widget.workout.rounds,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('${formatClock(snap.elapsed.floor())} done', style: p.display(14, color: p.muted)),
                    Text('${formatClock(snap.total - snap.elapsed)} left overall', style: p.display(14, color: p.muted)),
                  ]),
                ),
                const SizedBox(height: 10),
                _NextCard(next: next, round: round),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 76,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: p.onPhase(phase),
                          textStyle: p.display(22),
                        ),
                        onPressed: _togglePause,
                        icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded, size: 30),
                        label: Text(paused ? 'Resume' : 'Pause'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 76,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: p.ink,
                          side: BorderSide(color: p.ink, width: 3),
                          textStyle: p.display(22),
                        ),
                        onPressed: _end,
                        icon: const Icon(Icons.stop_rounded, size: 28),
                        label: const Text('End'),
                      ),
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  final Segment? next;
  final int round;
  const _NextCard({required this.next, required this.round});

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    final n = next;
    final String text;
    final IconData icon;
    if (n == null) {
      text = 'Finish';
      icon = Icons.flag_rounded;
    } else {
      text = n.phase == Phase.work ? 'Work · round ${round + 1}' : 'Rest';
      icon = phaseIcon(n.phase);
    }
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: p.ink, width: 2),
        borderRadius: BorderRadius.circular(FieldPalette.radius),
      ),
      child: Row(children: [
        Text('NEXT', style: p.label(color: p.ink.withValues(alpha: 0.8))),
        const SizedBox(width: 10),
        Icon(icon, color: p.ink),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: p.display(18))),
        if (n != null) Text(formatClock(n.length), style: p.display(22)),
      ]),
    );
  }
}

class _Dial extends StatelessWidget {
  final TimerSnapshot snap;
  final DialStyle style;
  final bool paused;
  final bool reduceMotion;
  final int round;
  final int rounds;

  const _Dial({
    required this.snap,
    required this.style,
    required this.paused,
    required this.reduceMotion,
    required this.round,
    required this.rounds,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    final phase = snap.segment.phase;
    final secs = snap.remaining.ceil();
    final tick = snap.isFinalSeconds && !paused;
    final remaining = formatClock(snap.remaining);

    // A stamp-like bounce on each of the final three seconds, timed with the
    // beeps. Calm and reduced motion keep only the pips.
    var scale = 1.0;
    var angle = 0.0;
    if (tick && style != DialStyle.calm && !reduceMotion) {
      final frac = snap.remaining - snap.remaining.floor();
      final k = math.pow(frac, 3).toDouble();
      scale = 1 + 0.07 * k;
      angle = (secs.isEven ? 1 : -1) * 0.035 * k;
    }

    final pips = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var n = 1; n <= 3; n++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: 4 - secs >= n ? p.ink : null,
              border: Border.all(color: p.ink, width: 3),
            ),
          ),
      ],
    );

    final centre = Column(mainAxisSize: MainAxisSize.min, children: [
      FittedBox(
        child: Text(
          remaining,
          style: p.display(style == DialStyle.big ? 150 : 92, height: 1),
        ),
      ),
      const SizedBox(height: 6),
      if (tick) pips else Text('ROUND $round OF $rounds', style: p.display(15).copyWith(letterSpacing: 1)),
    ]);

    final Widget face = style == DialStyle.big
        ? Padding(padding: const EdgeInsets.all(8), child: Center(child: centre))
        : CustomPaint(
            painter: _DialPainter(snap: snap, palette: p),
            child: LayoutBuilder(
              builder: (context, box) => Padding(
                padding: EdgeInsets.all(box.maxWidth * 0.22),
                child: Center(child: centre),
              ),
            ),
          );

    return Semantics(
      label: '${phaseWord(phase)}, $secs seconds left, round $round of $rounds${paused ? ', paused' : ''}',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(alignment: Alignment.center, children: [
          Positioned.fill(
            child: Opacity(
              opacity: paused ? 0.55 : 1,
              child: Transform.rotate(angle: angle, child: Transform.scale(scale: scale, child: face)),
            ),
          ),
          if (paused) const Positioned(bottom: 8, child: Stamp('PAUSED')),
        ]),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final TimerSnapshot snap;
  final FieldPalette palette;
  _DialPainter({required this.snap, required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    final p = palette;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    const start = -math.pi / 2;
    Paint stroke(Color color, double w, {bool round = false}) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
      ..color = color;

    // Outer ring: the whole workout, filling up.
    final outerW = r * 0.04;
    final outerR = r - outerW / 2;
    canvas.drawCircle(c, outerR, stroke(p.track, outerW));
    canvas.drawArc(Rect.fromCircle(center: c, radius: outerR), start, 2 * math.pi * snap.overallProgress, false,
        stroke(p.overall, outerW, round: true));

    // The paper stopwatch face with printed ticks.
    final faceR = r * 0.80;
    canvas.drawCircle(c, faceR, Paint()..color = p.surface);
    canvas.drawCircle(c, faceR, stroke(p.line, 1));
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final a = i * math.pi / 30;
      final dir = Offset(math.sin(a), -math.cos(a));
      final outer = r * 0.91;
      final inner = outer - r * (major ? 0.07 : 0.04);
      canvas.drawLine(c + dir * inner, c + dir * outer,
          stroke(p.ink.withValues(alpha: major ? 0.55 : 0.3), major ? 2.5 : 1.5));
    }

    // Main ring: the current phase, draining as it runs out.
    final mainW = r * 0.12;
    final mainR = r * 0.70;
    canvas.drawCircle(c, mainR, stroke(p.track, mainW));
    final sweep = 2 * math.pi * (1 - snap.phaseProgress);
    if (sweep > 0.001) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: mainR), start, sweep, false,
          stroke(p.phase(snap.segment.phase), mainW));
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.snap.elapsed != snap.elapsed || old.snap.segment != snap.segment || old.palette != palette;
}
