import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

import '../models/workout.dart';
import '../providers/app_providers.dart';
import '../theme/timer_theme.dart';
import '../widgets/field_widgets.dart';
import 'run_screen.dart';

/// Saved workouts. Edit pops back to the builder with the workout loaded.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  void _delete(BuildContext context, WidgetRef ref, Workout w, int index) {
    final n = ref.read(workoutsProvider.notifier);
    n.delete(w.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Deleted "${w.name}"'),
        action: SnackBarAction(label: 'Undo', onPressed: () => n.restore(w, index)),
      ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.field;
    final workouts = ref.watch(workoutsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Saved workouts')),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            if (workouts.isEmpty)
              FieldCard(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No saved workouts yet. Build one and tap Save.',
                  textAlign: TextAlign.center,
                  style: p.body(15, color: p.muted),
                ),
              ),
            for (final (i, w) in workouts.indexed) ...[
              FieldCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(w.name, style: p.display(21)),
                        const SizedBox(height: 6),
                        Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          PhaseTag(Phase.work, text: formatClock(w.work)),
                          PhaseTag(Phase.rest, text: formatClock(w.rest)),
                          Text('× ${w.rounds}', style: p.body(14, color: p.muted)),
                        ]),
                      ]),
                    ),
                    Text(formatClock(w.totalSeconds), style: p.display(28)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => RunScreen(workout: w),
                          fullscreenDialog: true,
                        )),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start'),
                        style: FilledButton.styleFrom(minimumSize: const Size(48, 48), textStyle: p.display(16)),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(w),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Delete ${w.name}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(context, ref, w, i),
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 4),
            Text(
              'Saved on this phone only. Nothing is uploaded.',
              textAlign: TextAlign.center,
              style: p.body(13, color: p.muted),
            ),
          ],
        ),
      ),
    );
  }
}
