import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

import '../models/workout.dart';
import '../providers/app_providers.dart';
import '../theme/timer_theme.dart';
import '../widgets/field_widgets.dart';
import 'run_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';

/// Whether rounds or total duration was set last; the other is derived.
enum _Basis { rounds, total }

/// The workout builder: name, Work, Rest, and Rounds and Total kept in sync.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _name = TextEditingController(text: 'Intervals');
  int _work = 40;
  int _rest = 20;
  int _rounds = 10;
  int _total = 10 * 60;
  _Basis _basis = _Basis.rounds;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  int get _cycle => _work + _rest;

  void _setWork(int v) => setState(() {
        _work = v.clamp(WorkoutLimits.minPhase, WorkoutLimits.maxPhase);
        _relink();
      });

  void _setRest(int v) => setState(() {
        _rest = v.clamp(WorkoutLimits.minPhase, WorkoutLimits.maxPhase);
        _relink();
      });

  void _setRounds(int v) => setState(() {
        _rounds = v.clamp(WorkoutLimits.minRounds, WorkoutLimits.maxRounds);
        _basis = _Basis.rounds;
        _relink();
      });

  void _setTotal(int v) => setState(() {
        _total = v.clamp(WorkoutLimits.minPhase, WorkoutLimits.maxTotal);
        _basis = _Basis.total;
        _relink();
      });

  void _relink() {
    if (_basis == _Basis.rounds) {
      _total = totalForRounds(_rounds, _work, _rest).clamp(1, WorkoutLimits.maxTotal);
    } else {
      _rounds = roundsForTotal(_total, _work, _rest);
    }
  }

  Workout _current() => Workout(
        id: '',
        name: _name.text.trim().isEmpty ? 'Intervals' : _name.text.trim(),
        work: _work,
        rest: _rest,
        rounds: _rounds,
        totalSeconds: _total,
      );

  void _load(Workout w) {
    setState(() {
      _name.text = w.name;
      _work = w.work;
      _rest = w.rest;
      _rounds = w.rounds;
      _total = w.totalSeconds;
      _basis = w.totalSeconds == totalForRounds(w.rounds, w.work, w.rest) ? _Basis.rounds : _Basis.total;
    });
  }

  Future<void> _start() async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RunScreen(workout: _current()),
      fullscreenDialog: true,
    ));
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final w = await ref.read(workoutsProvider.notifier).save(_current());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Saved "${w.name}" on this phone')));
  }

  Future<void> _openSaved() async {
    FocusScope.of(context).unfocus();
    final w = await Navigator.of(context).push<Workout>(MaterialPageRoute(builder: (_) => const SavedScreen()));
    if (w != null) _load(w);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    final saved = ref.watch(workoutsProvider).length;
    final partial = _basis == _Basis.total ? _total % _cycle : 0;

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Row(children: [
                Expanded(child: Semantics(header: true, child: Text('Interval Timer', style: p.display(30)))),
                IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
                ),
              ]),
              const SizedBox(height: 12),
              FieldCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('WORKOUT NAME', style: p.label()),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _name,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.sentences,
                    style: p.display(18),
                    decoration: const InputDecoration(counterText: '', hintText: 'Workout name'),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: _PhaseStepper(
                    phase: Phase.work,
                    seconds: _work,
                    onChanged: _setWork,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PhaseStepper(
                    phase: Phase.rest,
                    seconds: _rest,
                    onChanged: _setRest,
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              FieldCard(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _CountRow(
                    key: const Key('rounds'),
                    label: 'ROUNDS',
                    value: '$_rounds',
                    semantic: '$_rounds rounds',
                    onTapValue: () async {
                      final v = await askNumber(context, title: 'Rounds', initial: _rounds);
                      if (v != null) _setRounds(v);
                    },
                    onMinus: _rounds > WorkoutLimits.minRounds ? () => _setRounds(_rounds - 1) : null,
                    onPlus: _rounds < WorkoutLimits.maxRounds ? () => _setRounds(_rounds + 1) : null,
                    minusTip: 'One round fewer',
                    plusTip: 'One round more',
                  ),
                  Divider(height: 16, color: p.line),
                  _CountRow(
                    key: const Key('total'),
                    label: 'TOTAL TIME',
                    value: formatClock(_total),
                    semantic: 'Total ${formatClock(_total)}',
                    onTapValue: () async {
                      final v = await askDuration(context, title: 'Total time', initial: _total);
                      if (v != null) _setTotal(v);
                    },
                    onMinus: _total > WorkoutLimits.minPhase ? () => _setTotal(_total - 30) : null,
                    onPlus: _total < WorkoutLimits.maxTotal ? () => _setTotal(_total + 30) : null,
                    minusTip: '30 seconds less',
                    plusTip: '30 seconds more',
                  ),
                  if (partial > 0) ...[
                    const SizedBox(height: 6),
                    Text('The last round is shorter: $partial seconds.', style: p.body(14, color: p.muted)),
                  ],
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 64,
                    child: FilledButton.icon(
                      onPressed: _start,
                      icon: const Icon(Icons.play_arrow_rounded, size: 28),
                      label: Text('Start', style: p.display(20, color: p.onPrimary)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 64,
                    child: OutlinedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Save'),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              FieldCard(
                onTap: _openSaved,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                child: Row(children: [
                  Icon(Icons.list_rounded, color: p.ink),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Saved workouts', style: p.display(17))),
                  Text('$saved', style: p.body(15, color: p.muted)),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, color: p.muted),
                ]),
              ),
              const SizedBox(height: 18),
              Text(
                'Free forever · no ads · no account · works offline',
                textAlign: TextAlign.center,
                style: p.body(13, color: p.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhaseStepper extends StatelessWidget {
  final Phase phase;
  final int seconds;
  final ValueChanged<int> onChanged;
  const _PhaseStepper({required this.phase, required this.seconds, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    final name = phase.label;
    return FieldCard(
      key: Key(name.toLowerCase()),
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      child: Column(children: [
        PhaseTag(phase),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: '$name ${formatClock(seconds)}, tap to type',
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () async {
              final v = await askDuration(context, title: '$name time', initial: seconds);
              if (v != null) onChanged(v);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: FittedBox(child: Text(formatClock(seconds), style: p.display(40))),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          StepButton(
            icon: Icons.remove_rounded,
            tooltip: 'Less ${name.toLowerCase()} time',
            onStep: seconds > WorkoutLimits.minPhase ? () => onChanged(seconds - 5) : null,
          ),
          const SizedBox(width: 10),
          StepButton(
            icon: Icons.add_rounded,
            tooltip: 'More ${name.toLowerCase()} time',
            onStep: seconds < WorkoutLimits.maxPhase ? () => onChanged(seconds + 5) : null,
          ),
        ]),
      ]),
    );
  }
}

class _CountRow extends StatelessWidget {
  final String label;
  final String value;
  final String semantic;
  final VoidCallback onTapValue;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final String minusTip;
  final String plusTip;

  const _CountRow({
    super.key,
    required this.label,
    required this.value,
    required this.semantic,
    required this.onTapValue,
    required this.onMinus,
    required this.onPlus,
    required this.minusTip,
    required this.plusTip,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    return Row(children: [
      Expanded(
        child: Semantics(
          button: true,
          label: '$semantic, tap to type',
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTapValue,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: p.label()),
                Text(value, style: p.display(34)),
              ]),
            ),
          ),
        ),
      ),
      StepButton(icon: Icons.remove_rounded, tooltip: minusTip, onStep: onMinus),
      const SizedBox(width: 10),
      StepButton(icon: Icons.add_rounded, tooltip: plusTip, onStep: onPlus),
    ]);
  }
}
