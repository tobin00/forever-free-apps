// Renders the main screens at phone, landscape and tablet sizes. A layout
// overflow is reported as a Flutter error, which fails the test.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ff_country_flags/app.dart';

const sizes = {
  'phone portrait': Size(390, 844),
  'phone landscape': Size(844, 390),
  'tablet portrait': Size(1024, 1366),
  'tablet landscape': Size(1366, 1024),
};

void main() {
  for (final entry in sizes.entries) {
    for (final screen in ['Flashcards', 'Quiz — Multiple Choice', 'Quiz — Typing', 'List of All Flags']) {
      testWidgets('$screen lays out on ${entry.key}', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        appRouter.go('/'); // the router is app-global: start each case at home

        await tester.pumpWidget(const ProviderScope(child: CountryFlagsApp()));
        await tester.pump(const Duration(milliseconds: 500));

        final card = find.text(screen);
        await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).first);
        await tester.tap(card);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text(screen), findsNothing);
      });
    }
  }
}
