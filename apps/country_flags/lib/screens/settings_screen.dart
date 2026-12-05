import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/mistakes_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/flags_theme.dart';
import '../widgets/ui.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final themeMode = ref.watch(settingsProvider);
    final style = ref.watch(appStyleProvider);

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 10),
          child: Semantics(header: true, child: Text(text.toUpperCase(), style: p.eyebrow())),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(p.isArcade ? 'SETTINGS' : 'Settings'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading('Look'),
                LayoutBuilder(builder: (context, c) {
                  final cards = [
                    for (final s in AppStyle.values)
                      _StyleCard(
                        style: s,
                        selected: s == style,
                        brightness: Theme.of(context).brightness,
                        onTap: () => ref.read(appStyleProvider.notifier).setStyle(s),
                      ),
                  ];
                  if (c.maxWidth < 360) {
                    return Column(children: [cards[0], const SizedBox(height: 10), cards[1]]);
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 10),
                        Expanded(child: cards[1]),
                      ],
                    ),
                  );
                }),
                heading('Light or dark'),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('Auto'), icon: Icon(Icons.brightness_auto_outlined)),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (v) => ref.read(settingsProvider.notifier).setThemeMode(v.first),
                ),
                heading('Progress'),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'A flag is mastered when you get it right $masteryStreak times in a row, each time in a different quiz. It then earns a stamp in your passport and lights up its dot on the map. A later miss sends it back to Mistakes, but the stamp stays.',
                        style: p.body(14),
                      ),
                      const SizedBox(height: 12),
                      BigButton(
                        label: 'Start over',
                        outlined: true,
                        color: p.wrong,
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
            'This clears your passport stamps, day streak, daily score and mistakes list. It cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Start over')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(progressProvider.notifier).reset();
      await ref.read(mistakesProvider.notifier).clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your progress was cleared.')));
      }
    }
  }
}

/// A small preview of a look, drawn in that look's own colours.
class _StyleCard extends StatelessWidget {
  final AppStyle style;
  final bool selected;
  final Brightness brightness;
  final VoidCallback onTap;

  const _StyleCard({required this.style, required this.selected, required this.brightness, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final current = context.palette;
    final s = FlagsPalette.of(style, brightness);
    final radius = BorderRadius.circular(16);
    return Semantics(
      selected: selected,
      button: true,
      label: '${style.label} look. ${style.description}',
      child: ExcludeSemantics(
        child: Material(
          color: s.bg,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: selected ? current.primary : current.line, width: selected ? 3 : 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.isArcade ? style.label.toUpperCase() : style.label,
                          style: s.display(s.isArcade ? 18 : 22, color: s.isArcade ? s.highlight : s.ink),
                        ),
                      ),
                      if (selected) Icon(Icons.check_circle, color: current.primary),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(style.description, style: s.body(12, color: s.muted)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final c in [s.primary, s.secondary, ...s.regions.values.take(3)])
                        Container(
                          width: 18,
                          height: 18,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: c,
                            borderRadius: BorderRadius.circular(s.isArcade ? 9 : 4),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
