import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers/app_providers.dart';
import 'screens/home_screen.dart';
import 'theme/timer_theme.dart';

class IntervalTimerApp extends ConsumerWidget {
  const IntervalTimerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsProvider.select((s) => s.themeMode));
    return MaterialApp(
      title: 'Interval Timer',
      theme: buildFieldTheme(Brightness.light),
      darkTheme: buildFieldTheme(Brightness.dark),
      themeMode: mode,
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
