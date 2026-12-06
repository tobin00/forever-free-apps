import 'package:flutter_test/flutter_test.dart';
import 'package:interval_timer/engine/timer_session.dart';
import 'package:interval_timer/models/workout.dart';

void main() {
  const w = Workout(id: '', name: 'T', work: 10, rest: 5, rounds: 2, totalSeconds: 30);
  late Duration now;
  late TimerSession s;

  setUp(() {
    now = Duration.zero;
    s = TimerSession(w, now: () => now);
  });

  test('time comes from the clock, not ticks', () {
    s.start();
    now = const Duration(milliseconds: 12500);
    final snap = s.snapshot();
    expect(snap.segment.phase, Phase.rest);
    expect(snap.remaining, closeTo(2.5, 1e-9));
    expect(snap.isFinalSeconds, isTrue);
  });

  test('pause freezes elapsed time and resume continues', () {
    s.start();
    now = const Duration(seconds: 4);
    s.pause();
    now = const Duration(seconds: 100);
    expect(s.elapsed, 4);
    s.start();
    now = const Duration(seconds: 101);
    expect(s.elapsed, 5);
  });

  test('cues fire once each, in order', () {
    s.start();
    now = const Duration(milliseconds: 7050);
    expect(s.takeDueCues(), const [Cue(7)]);
    expect(s.takeDueCues(), isEmpty);
    now = const Duration(milliseconds: 9010);
    // Cue 8 is over a second late by now, so only cue 9 plays.
    expect(s.takeDueCues(), const [Cue(9, isFinal: true)]);
  });

  test('cues missed while away are dropped, not played late', () {
    s.start();
    now = const Duration(seconds: 13, milliseconds: 100);
    expect(s.takeDueCues(), const [Cue(13)]);
  });

  test('finishes at the total', () {
    s.start();
    now = const Duration(seconds: 40);
    final snap = s.snapshot();
    expect(snap.isDone, isTrue);
    expect(snap.elapsed, 30);
    expect(snap.isLastSegment, isTrue);
  });
}
