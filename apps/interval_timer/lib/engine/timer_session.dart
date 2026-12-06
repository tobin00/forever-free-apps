import '../models/workout.dart';

/// What the running screen shows at one instant.
class TimerSnapshot {
  final double elapsed;
  final Segment segment;
  final bool isLastSegment;
  final double total;

  const TimerSnapshot({
    required this.elapsed,
    required this.segment,
    required this.isLastSegment,
    required this.total,
  });

  double get remaining => (segment.end - elapsed).clamp(0, double.infinity);
  double get phaseProgress =>
      segment.length == 0 ? 1 : ((elapsed - segment.start) / segment.length).clamp(0, 1);
  double get overallProgress => total == 0 ? 1 : (elapsed / total).clamp(0, 1);
  bool get isFinalSeconds => remaining <= 3 && remaining > 0;
  bool get isDone => elapsed >= total;
}

/// A workout in progress. Time is always derived from a monotonic clock, never
/// counted up tick by tick, so a delayed frame can't make the timer drift.
class TimerSession {
  final Workout workout;
  final List<Segment> segments;
  final List<Cue> cues;
  final Duration Function() _now;

  Duration _banked = Duration.zero;
  Duration? _runningSince;
  int _nextCue = 0;

  TimerSession._(this.workout, this.segments, this._now) : cues = buildCues(segments);

  factory TimerSession(Workout workout, {required Duration Function() now}) =>
      TimerSession._(
        workout,
        buildSegments(work: workout.work, rest: workout.rest, total: workout.totalSeconds),
        now,
      );

  bool get isRunning => _runningSince != null;

  double get elapsed {
    var d = _banked;
    final since = _runningSince;
    if (since != null) d += _now() - since;
    final s = d.inMicroseconds / Duration.microsecondsPerSecond;
    return s.clamp(0, workout.totalSeconds.toDouble());
  }

  void start() {
    if (isRunning) return;
    _runningSince = _now();
    _skipPastCues();
  }

  void pause() {
    final since = _runningSince;
    if (since == null) return;
    _banked += _now() - since;
    _runningSince = null;
  }

  TimerSnapshot snapshot() {
    final e = elapsed;
    var i = segments.indexWhere((s) => e < s.end);
    if (i < 0) i = segments.length - 1;
    return TimerSnapshot(
      elapsed: e,
      segment: segments[i],
      isLastSegment: i == segments.length - 1,
      total: workout.totalSeconds.toDouble(),
    );
  }

  /// Cues whose time has arrived since the last call. A cue more than
  /// [lateLimit] seconds old is dropped (e.g. after the app was in the
  /// background) rather than played late.
  List<Cue> takeDueCues({double lateLimit = 0.35}) {
    final e = elapsed;
    final due = <Cue>[];
    while (_nextCue < cues.length && cues[_nextCue].time <= e) {
      final cue = cues[_nextCue++];
      if (e - cue.time <= lateLimit) due.add(cue);
    }
    return due;
  }

  void _skipPastCues() {
    final e = elapsed;
    while (_nextCue < cues.length && cues[_nextCue].time < e) {
      _nextCue++;
    }
  }
}
