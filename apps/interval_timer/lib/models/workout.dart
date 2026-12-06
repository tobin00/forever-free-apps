/// A saved interval workout: alternating Work and Rest phases, starting on
/// Work, running until [totalSeconds].
class Workout {
  final String id;
  final String name;
  final int work;
  final int rest;
  final int rounds;
  final int totalSeconds;

  const Workout({
    required this.id,
    required this.name,
    required this.work,
    required this.rest,
    required this.rounds,
    required this.totalSeconds,
  });

  int get cycle => work + rest;

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'work': work,
        'rest': rest,
        'rounds': rounds,
        'total': totalSeconds,
      };

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
        id: json['id'] as String,
        name: json['name'] as String,
        work: (json['work'] as num).toInt(),
        rest: (json['rest'] as num).toInt(),
        rounds: (json['rounds'] as num).toInt(),
        totalSeconds: (json['total'] as num).toInt(),
      );
}

/// Limits shared by the editor and validation.
class WorkoutLimits {
  static const minPhase = 3;
  static const maxPhase = 3600;
  static const minRounds = 1;
  static const maxRounds = 999;
  static const maxTotal = 24 * 3600;
}

/// Rounds and total duration are linked through `work + rest`.
int totalForRounds(int rounds, int work, int rest) => rounds * (work + rest);

/// Whole rounds needed to cover [total]; the last one may be partial.
int roundsForTotal(int total, int work, int rest) {
  final c = work + rest;
  if (c <= 0) return 1;
  return ((total + c - 1) ~/ c).clamp(WorkoutLimits.minRounds, WorkoutLimits.maxRounds);
}

/// Describes a final partial round, or null when the total divides evenly.
String? partialRoundNote(int total, int work, int rest) {
  final c = work + rest;
  if (c <= 0) return null;
  final partial = total % c;
  if (partial == 0) return null;
  final full = total ~/ c;
  return '$full full rounds, then a final $partial-second partial round.';
}

enum Phase { work, rest }

extension PhaseLabel on Phase {
  String get label => this == Phase.work ? 'Work' : 'Rest';
  Phase get other => this == Phase.work ? Phase.rest : Phase.work;
}

class Segment {
  final Phase phase;
  final int start;
  final int end;
  const Segment(this.phase, this.start, this.end);
  int get length => end - start;
}

/// The phases of a workout, starting on Work and cut off at [total].
List<Segment> buildSegments({required int work, required int rest, required int total}) {
  final out = <Segment>[];
  if (work <= 0 || rest <= 0) return out;
  var at = 0;
  var phase = Phase.work;
  while (at < total) {
    final length = (phase == Phase.work ? work : rest).clamp(0, total - at);
    out.add(Segment(phase, at, at + length));
    at += length;
    phase = phase.other;
  }
  return out;
}

/// One audio cue: a beep at [time] seconds into the workout.
class Cue {
  final int time;
  /// The final beep of a phase, 50% longer and a little higher.
  final bool isFinal;
  const Cue(this.time, {this.isFinal = false});

  @override
  bool operator ==(Object other) => other is Cue && other.time == time && other.isFinal == isFinal;
  @override
  int get hashCode => Object.hash(time, isFinal);
  @override
  String toString() => 'Cue($time${isFinal ? ', final' : ''})';
}

/// Short, short, long beeps at 3, 2 and 1 seconds before every phase ends.
List<Cue> buildCues(List<Segment> segments) {
  final cues = <Cue>[];
  for (final s in segments) {
    for (final offset in const [3, 2, 1]) {
      final t = s.end - offset;
      if (t > s.start) cues.add(Cue(t, isFinal: offset == 1));
    }
  }
  return cues;
}

String formatClock(num seconds) {
  final s = seconds.ceil().clamp(0, 1 << 30);
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = (s % 60).toString().padLeft(2, '0');
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$sec';
  return '$m:$sec';
}
