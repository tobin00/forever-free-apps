import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

import '../models/workout.dart';
import '../providers/app_providers.dart';
import '../theme/timer_theme.dart';
import '../widgets/number_field.dart';
import 'about_screen.dart';
import 'run_screen.dart';
import 'settings_screen.dart';

/// Whether rounds or total duration was set last; the other is derived.
enum _Basis { rounds, total }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _name = TextEditingController(text: 'Intervals');
  int _work = 45;
  int _rest = 15;
  int _rounds = 30;
  int _total = 30 * 60;
  _Basis _basis = _Basis.rounds;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _setWork(int v) => setState(() {
        _work = v;
        _relink();
      });

  void _setRest(int v) => setState(() {
        _rest = v;
        _relink();
      });

  void _setRounds(int v) => setState(() {
        _rounds = v;
        _basis = _Basis.rounds;
        _relink();
      });

  void _setTotal(int v) => setState(() {
        _total = v;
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

  Workout _current({String id = ''}) => Workout(
        id: id,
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
      _basis = _Basis.total;
    });
  }

  Future<void> _start() async {
    FocusScope.of(context).unfocus();
    if (_total < WorkoutLimits.minPhase) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RunScreen(workout: _current()),
      fullscreenDialog: true,
    ));
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final w = await ref.read(workoutsProvider.notifier).save(_current());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved "${w.name}"')));
  }

  Future<void> _editTotal() async {
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _TotalDialog(initial: _total),
    );
    if (result != null) _setTotal(result.clamp(WorkoutLimits.minPhase, WorkoutLimits.maxTotal));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final workouts = ref.watch(workoutsProvider);
    final partial = _basis == _Basis.total ? partialRoundNote(_total, _work, _rest) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interval Timer'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.tune),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
          ),
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen())),
          ),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text('Build a workout', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('$_work sec work + $_rest sec rest', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Workout name', border: OutlineInputBorder(), counterText: ''),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(builder: (context, c) {
              final cols = c.maxWidth >= 520 ? 2 : 1;
              final fields = <Widget>[
                NumberField(
                  key: const Key('work'),
                  label: 'Work',
                  value: _work,
                  min: WorkoutLimits.minPhase,
                  max: WorkoutLimits.maxPhase,
                  step: 5,
                  suffix: 'sec',
                  accent: workAccent,
                  onChanged: _setWork,
                ),
                NumberField(
                  key: const Key('rest'),
                  label: 'Rest',
                  value: _rest,
                  min: WorkoutLimits.minPhase,
                  max: WorkoutLimits.maxPhase,
                  step: 5,
                  suffix: 'sec',
                  accent: restAccent,
                  onChanged: _setRest,
                ),
                NumberField(
                  key: const Key('rounds'),
                  label: 'Rounds',
                  value: _rounds,
                  min: WorkoutLimits.minRounds,
                  max: WorkoutLimits.maxRounds,
                  onChanged: _setRounds,
                ),
                _TotalTile(
                  total: _total,
                  onTap: _editTotal,
                  onMinus: _total > 60 ? () => _setTotal(((_total - 1) ~/ 60) * 60) : null,
                  onPlus: () => _setTotal(((_total ~/ 60) + 1) * 60),
                ),
              ];
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final f in fields)
                    SizedBox(width: (c.maxWidth - 12 * (cols - 1)) / cols, child: f),
                ],
              );
            }),
            if (partial != null) ...[
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.info_outline, size: 18, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(child: Text(partial, style: theme.textTheme.bodySmall)),
              ]),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start workout'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Save workout'),
              ),
            ),
            const SizedBox(height: 28),
            Text('Saved workouts', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            Text('Stored privately on this device.', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            if (workouts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No saved workouts yet.'),
              )
            else
              for (final w in workouts)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    minVerticalPadding: 12,
                    title: Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${w.work}s work · ${w.rest}s rest · ${formatClock(w.totalSeconds)}'),
                    onTap: () => _load(w),
                    trailing: IconButton(
                      tooltip: 'Delete ${w.name}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref.read(workoutsProvider.notifier).delete(w.id),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _TotalTile extends StatelessWidget {
  final int total;
  final VoidCallback onTap;
  final VoidCallback? onMinus;
  final VoidCallback onPlus;

  const _TotalTile({required this.total, required this.onTap, required this.onMinus, required this.onPlus});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: const Key('total'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: theme.colorScheme.primary, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
          Row(children: [
            IconButton(
              tooltip: 'One minute less',
              onPressed: onMinus,
              icon: const Icon(Icons.remove),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
            Expanded(
              child: Semantics(
                button: true,
                label: 'Total duration ${formatClock(total)}, tap to edit',
                excludeSemantics: true,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      formatClock(total),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'One minute more',
              onPressed: onPlus,
              icon: const Icon(Icons.add),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ]),
        ],
      ),
    );
  }
}

class _TotalDialog extends StatefulWidget {
  final int initial;
  const _TotalDialog({required this.initial});

  @override
  State<_TotalDialog> createState() => _TotalDialogState();
}

class _TotalDialogState extends State<_TotalDialog> {
  late final _min = TextEditingController(text: '${widget.initial ~/ 60}');
  late final _sec = TextEditingController(text: '${widget.initial % 60}');

  @override
  void dispose() {
    _min.dispose();
    _sec.dispose();
    super.dispose();
  }

  void _done() {
    final m = int.tryParse(_min.text) ?? 0;
    final s = int.tryParse(_sec.text) ?? 0;
    Navigator.of(context).pop(m * 60 + s);
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(String label) => InputDecoration(labelText: label, border: const OutlineInputBorder());
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return AlertDialog(
      title: const Text('Total duration'),
      content: Row(children: [
        Expanded(
          child: TextField(
            controller: _min,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: deco('Minutes'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _sec,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: deco('Seconds'),
            onSubmitted: (_) => _done(),
          ),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _done, child: const Text('Set')),
      ],
    );
  }
}
