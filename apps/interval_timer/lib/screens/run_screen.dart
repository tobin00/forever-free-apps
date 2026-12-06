import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../audio/beeper.dart';
import '../engine/timer_session.dart';
import '../models/workout.dart';
import '../providers/app_providers.dart';
import '../theme/timer_theme.dart';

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

class RunScreen extends ConsumerStatefulWidget {
  final Workout workout;
  const RunScreen({super.key, required this.workout});

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _clock = Stopwatch()..start();
  late final TimerSession _session = TimerSession(widget.workout, now: () => _clock.elapsed);
  late final Ticker _ticker = createTicker(_onTick);
  late final CuePlayer _cues = ref.read(cuePlayerFactoryProvider)();
  late final _wake = ref.read(wakeLockProvider);
  late TimerSnapshot _snap = _session.snapshot();
  bool _complete = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final s = ref.read(settingsProvider);
    _cues.prepare(s.sound, s.volume).catchError((_) {});
    _session.start();
    _ticker.start();
    _wake(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _cues.dispose();
    _wake(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _session.isRunning) {
      _wake(true);
    }
  }

  void _onTick(Duration _) {
    for (final cue in _session.takeDueCues()) {
      _cues.beep(isFinal: cue.isFinal).catchError((_) {});
      if (cue.isFinal) HapticFeedback.mediumImpact();
    }
    final snap = _session.snapshot();
    setState(() => _snap = snap);
    if (snap.isDone) _finish();
  }

  void _finish() {
    _ticker.stop();
    _session.pause();
    _wake(false);
    setState(() => _complete = true);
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

  Future<void> _end() async {
    if (_complete) {
      Navigator.of(context).pop();
      return;
    }
    final wasRunning = _session.isRunning;
    if (wasRunning) _togglePause();
    final end = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End workout?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Keep going')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('End')),
        ],
      ),
    );
    if (!mounted) return;
    if (end == true) {
      Navigator.of(context).pop();
    } else if (wasRunning) {
      _togglePause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final palette = DialPalette.of(settings.style, Theme.of(context).brightness);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final snap = _snap;
    final phase = snap.segment.phase;
    final paused = !_session.isRunning && !_complete;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _end();
      },
      child: Scaffold(
        backgroundColor: palette.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              children: [
                Row(children: [
                  Expanded(
                    child: Text(
                      widget.workout.name,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(color: palette.muted, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    tooltip: _complete ? 'Close' : 'End workout',
                    onPressed: _end,
                    icon: Icon(Icons.close_rounded, color: palette.onBackground),
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  ),
                ]),
                Expanded(
                  child: Center(
                    child: _complete
                        ? _CompleteView(workout: widget.workout, palette: palette)
                        : _Dial(
                            snap: snap,
                            palette: palette,
                            paused: paused,
                            reduceMotion: reduceMotion,
                          ),
                  ),
                ),
                if (!_complete) ...[
                  Text(
                    snap.isLastSegment ? 'Final phase' : 'Next · ${phase.other.label}',
                    style: textTheme.titleMedium?.copyWith(color: palette.muted),
                  ),
                  const SizedBox(height: 16),
                  _OverallBar(snap: snap, palette: palette),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.onBackground,
                        foregroundColor: palette.background,
                        textStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      onPressed: _togglePause,
                      icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                      label: Text(paused ? 'Resume' : 'Pause'),
                    ),
                  ),
                ] else
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.onBackground,
                        foregroundColor: palette.background,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Done'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dial extends StatelessWidget {
  final TimerSnapshot snap;
  final DialPalette palette;
  final bool paused;
  final bool reduceMotion;

  const _Dial({required this.snap, required this.palette, required this.paused, required this.reduceMotion});

  @override
  Widget build(BuildContext context) {
    final phase = snap.segment.phase;
    final colors = palette.colorsFor(phase);
    // A strong tick on each of the final three seconds, synced with the beeps.
    var scale = 1.0;
    if (snap.isFinalSeconds && !reduceMotion && !paused) {
      final frac = snap.remaining - snap.remaining.floor();
      scale = 1 + 0.06 * math.pow(frac, 3);
    }
    final textTheme = Theme.of(context).textTheme;
    final remaining = formatClock(snap.remaining);

    return Semantics(
      liveRegion: true,
      label: '${phase.label}, $remaining remaining${paused ? ', paused' : ''}',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: Transform.scale(
          scale: scale,
          child: CustomPaint(
            painter: _DialPainter(snap: snap, palette: palette),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                      phase == Phase.work ? Icons.local_fire_department_rounded : Icons.self_improvement_rounded,
                      color: colors.first,
                      size: 30,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      phase.label.toUpperCase(),
                      style: textTheme.titleLarge?.copyWith(
                        color: colors.first,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                  ]),
                  FittedBox(
                    child: Text(
                      remaining,
                      style: textTheme.displayLarge?.copyWith(
                        color: palette.onBackground,
                        fontWeight: FontWeight.w800,
                        fontSize: 96,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (paused)
                    Text('Paused', style: textTheme.titleMedium?.copyWith(color: palette.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final TimerSnapshot snap;
  final DialPalette palette;
  _DialPainter({required this.snap, required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final colors = palette.colorsFor(snap.segment.phase);
    const start = -math.pi / 2;

    // Outer ring: whole-workout progress.
    const outerW = 6.0;
    final outerR = radius - outerW / 2;
    final outerRect = Rect.fromCircle(center: center, radius: outerR);
    canvas.drawCircle(center, outerR, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerW
      ..color = palette.track);
    canvas.drawArc(outerRect, start, 2 * math.pi * snap.overallProgress, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerW
      ..strokeCap = StrokeCap.round
      ..color = palette.muted);

    // Main ring: the current phase, emptying as time runs out.
    const mainW = 22.0;
    final mainR = radius - outerW - 14 - mainW / 2;
    final mainRect = Rect.fromCircle(center: center, radius: mainR);
    canvas.drawCircle(center, mainR, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = mainW
      ..color = palette.track);
    final sweep = 2 * math.pi * (1 - snap.phaseProgress);
    if (sweep > 0.001) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = mainW
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: 2 * math.pi,
          colors: [colors.first, colors.last, colors.first],
          transform: const GradientRotation(start),
        ).createShader(mainRect);
      if (palette.glow) {
        canvas.drawArc(mainRect, start, sweep, false, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = mainW + 10
          ..strokeCap = StrokeCap.round
          ..color = colors.first.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
      }
      canvas.drawArc(mainRect, start, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.snap != snap || old.palette != palette;
}

class _OverallBar extends StatelessWidget {
  final TimerSnapshot snap;
  final DialPalette palette;
  const _OverallBar({required this.snap, required this.palette});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: palette.muted,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(formatClock(snap.elapsed.floor()), style: style),
        Text(formatClock(snap.total), style: style),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: snap.overallProgress,
          minHeight: 6,
          backgroundColor: palette.track,
          color: palette.muted,
          semanticsLabel: 'Workout progress',
        ),
      ),
    ]);
  }
}

class _CompleteView extends StatelessWidget {
  final Workout workout;
  final DialPalette palette;
  const _CompleteView({required this.workout, required this.palette});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.emoji_events_rounded, size: 96, color: palette.work.first),
      const SizedBox(height: 12),
      Text('Workout complete', style: t.headlineMedium?.copyWith(color: palette.onBackground, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Text(
        '${formatClock(workout.totalSeconds)} · ${workout.work}s work · ${workout.rest}s rest',
        style: t.titleMedium?.copyWith(color: palette.muted),
      ),
    ]);
  }
}
