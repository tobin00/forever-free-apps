// Renders every tab at phone, landscape and tablet sizes. A layout overflow
// is reported as a Flutter error, which fails the test.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nato_alphabet/app.dart';
import 'package:nato_alphabet/providers/theme_mode_provider.dart';

// Phones are locked to portrait (lib/main.dart), so no phone landscape case.
const sizes = {
  'small phone': Size(360, 640),
  'phone portrait': Size(390, 844),
  'tablet portrait': Size(1024, 1366),
  'tablet landscape': Size(1366, 1024),
};

void main() {
  for (final entry in sizes.entries) {
    testWidgets('all tabs lay out on ${entry.key}', (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const NatoAlphabetApp(),
      ));
      await tester.pumpAndSettle();

      for (final tab in ['Letter Quiz', 'Word Quiz', 'Voice Quiz', 'Reference']) {
        await tester.tap(find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ));
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  }
}
