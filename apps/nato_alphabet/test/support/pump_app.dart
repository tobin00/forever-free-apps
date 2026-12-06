import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nato_alphabet/app.dart';
import 'package:nato_alphabet/providers/theme_mode_provider.dart';

/// Starts the whole app with empty preferences (or [prefs]) and opens
/// [route]. Returns the provider container so a test can read or drive the
/// quiz state.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  String route = '/',
  Object? extra,
  Size? size,
  bool dark = false,
  double textScale = 1,
  Map<String, Object> prefs = const {},
}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  if (dark) {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
  );
  addTearDown(container.dispose);
  appRouter.go('/');
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: const NatoAlphabetApp(),
  ));
  await tester.pump();
  if (route != '/') {
    if (extra != null) {
      appRouter.push(route, extra: extra);
    } else {
      appRouter.push(route);
    }
  }
  await settle(tester);
  return container;
}

/// Lets animations run for a while without waiting for endless ones (the
/// microphone pulse) to stop.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
