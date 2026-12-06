import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/progress_provider.dart';
import '../providers/theme_mode_provider.dart';
import '../providers/voice_quiz_settings_provider.dart';
import '../theme/notes_theme.dart';
import '../widgets/ui.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final themeMode = ref.watch(themeModeProvider);
    final voiceOn = ref.watch(voiceQuizEnabledProvider);
    final online = ref.watch(voiceOnlineAllowedProvider);

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 10),
          child: Semantics(
              header: true,
              child: Text(text.toUpperCase(), style: p.eyebrow())),
        );

    return Scaffold(
      appBar:
          AppBar(title: const Text('Settings'), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading('Light or dark'),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Auto'),
                        icon: Icon(Icons.brightness_auto_outlined)),
                    ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined)),
                    ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined)),
                  ],
                  selected: {themeMode},
                  showSelectedIcon: false,
                  onSelectionChanged: (v) => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(v.first),
                ),
                const SizedBox(height: 6),
                Text('Auto follows your phone’s light or dark setting.',
                    style: p.body(13, color: p.muted)),
                heading('Voice quiz'),
                Panel(
                  padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                  child: MergeSemantics(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Say it out loud',
                                  style: p.body(16, weight: FontWeight.w600)),
                              Text(
                                  'Uses your microphone to check spoken answers',
                                  style: p.body(13, color: p.muted)),
                            ],
                          ),
                        ),
                        Switch(
                          value: voiceOn,
                          onChanged: (v) => ref
                              .read(voiceQuizEnabledProvider.notifier)
                              .setEnabled(v),
                        ),
                      ],
                    ),
                  ),
                ),
                // Only shown once chosen in the voice quiz, so it can be
                // turned off again.
                if (online) ...[
                  const SizedBox(height: 10),
                  Panel(
                    padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                    child: MergeSemantics(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Online speech recognition',
                                    style: p.body(16, weight: FontWeight.w600)),
                                Text(
                                    'Your phone’s speech service hears each answer, for phones that can’t listen offline',
                                    style: p.body(13, color: p.muted)),
                              ],
                            ),
                          ),
                          Switch(
                            value: online,
                            onChanged: (v) => ref
                                .read(voiceOnlineAllowedProvider.notifier)
                                .setAllowed(v),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                heading('Progress'),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'A letter counts as known after you get it right $knownStreak times in a row, each time in a different round. Your streak, known letters and best scores are kept on this phone only.',
                        style: p.body(14),
                      ),
                      const SizedBox(height: 12),
                      BigButton(
                        label: 'Start over',
                        outlined: true,
                        icon: Icons.restart_alt_rounded,
                        onPressed: () => _confirmReset(context, ref),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start over?'),
        content: const Text(
            'This clears your day streak, known letters and best scores. It cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Start over')),
        ],
      ),
    );
    if (ok == true) {
      ref.read(progressProvider.notifier).reset();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Your progress was cleared.')));
      }
    }
  }
}
