import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

import '../audio/beeper.dart';
import '../providers/app_providers.dart';
import '../theme/timer_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _preview = Beeper();

  @override
  void dispose() {
    _preview.dispose();
    super.dispose();
  }

  Future<void> _play(TimerSettings s) async {
    try {
      await _preview.prepare(s.sound, s.volume);
      await _preview.beep(isFinal: false);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    Widget heading(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
          child: Text(t, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            heading('Sound'),
            SegmentedButton<BeepSound>(
              segments: [
                for (final b in BeepSound.values) ButtonSegment(value: b, label: Text(b.label)),
              ],
              selected: {s.sound},
              onSelectionChanged: (v) {
                final next = s.copyWith(sound: v.first);
                n.update(next);
                _play(next);
              },
            ),
            heading('Volume'),
            Row(children: [
              Icon(s.volume == 0 ? Icons.volume_off : Icons.volume_down),
              Expanded(
                child: Slider(
                  value: s.volume,
                  divisions: 20,
                  label: s.volume == 0 ? 'Muted' : '${(s.volume * 100).round()}%',
                  semanticFormatterCallback: (v) => v == 0 ? 'Muted' : '${(v * 100).round()} percent',
                  onChanged: (v) => n.update(s.copyWith(volume: v)),
                  onChangeEnd: (v) => _play(s.copyWith(volume: v)),
                ),
              ),
              const Icon(Icons.volume_up),
            ]),
            Text(
              'The last three seconds of every phase: short beep, short beep, then a longer final beep.',
              style: theme.textTheme.bodySmall,
            ),
            heading('Timer look'),
            SegmentedButton<DialStyle>(
              segments: [
                for (final d in DialStyle.values) ButtonSegment(value: d, label: Text(d.label)),
              ],
              selected: {s.style},
              onSelectionChanged: (v) => n.update(s.copyWith(style: v.first)),
            ),
            heading('Appearance'),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => n.update(s.copyWith(themeMode: v.first)),
            ),
          ],
        ),
      ),
    );
  }
}
