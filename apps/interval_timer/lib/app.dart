import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

import 'providers/app_providers.dart';
import 'screens/home_screen.dart';

class IntervalTimerApp extends ConsumerWidget {
  const IntervalTimerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsProvider.select((s) => s.themeMode));
    return MaterialApp(
      title: 'Interval Timer',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
