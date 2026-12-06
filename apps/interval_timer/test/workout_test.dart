import 'package:flutter_test/flutter_test.dart';
import 'package:interval_timer/models/workout.dart';

void main() {
  test('rounds and total are linked through work + rest', () {
    expect(totalForRounds(30, 45, 15), 1800);
    expect(roundsForTotal(1800, 45, 15), 30);
    expect(roundsForTotal(1810, 45, 15), 31);
    expect(roundsForTotal(0, 45, 15), 1);
  });

  test('partial round note only when total does not divide evenly', () {
    expect(partialRoundNote(1800, 45, 15), isNull);
    expect(partialRoundNote(130, 45, 15), '2 full rounds, then a final 10-second partial round.');
  });

  test('segments start on work, alternate and stop at the total', () {
    final s = buildSegments(work: 45, rest: 15, total: 130);
    expect(s.map((x) => (x.phase, x.start, x.end)).toList(), [
      (Phase.work, 0, 45),
      (Phase.rest, 45, 60),
      (Phase.work, 60, 105),
      (Phase.rest, 105, 120),
      (Phase.work, 120, 130),
    ]);
  });

  test('3-2-1 cues before every phase end, final one long', () {
    final cues = buildCues(buildSegments(work: 10, rest: 5, total: 15));
    expect(cues, const [
      Cue(7), Cue(8), Cue(9, isFinal: true),
      Cue(12), Cue(13), Cue(14, isFinal: true),
    ]);
  });

  test('a phase shorter than 3 seconds only gets the cues that fit', () {
    final cues = buildCues(buildSegments(work: 10, rest: 5, total: 12));
    // The last (partial) work phase is 10..12: only a cue at 11 fits.
    expect(cues.last, const Cue(11, isFinal: true));
    expect(cues.where((c) => c.time >= 10), const [Cue(11, isFinal: true)]);
  });

  test('json round trip', () {
    const w = Workout(id: 'a', name: 'Tabata', work: 20, rest: 10, rounds: 8, totalSeconds: 240);
    final back = Workout.fromJson(w.toJson());
    expect((back.id, back.name, back.work, back.rest, back.rounds, back.totalSeconds),
        ('a', 'Tabata', 20, 10, 8, 240));
  });

  test('formatClock', () {
    expect(formatClock(45), '0:45');
    expect(formatClock(44.2), '0:45');
    expect(formatClock(1800), '30:00');
    expect(formatClock(3725), '1:02:05');
  });
}
