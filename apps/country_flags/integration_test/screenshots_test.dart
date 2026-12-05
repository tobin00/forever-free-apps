// Store screenshots. Runs on a device or emulator; the host-side driver
// (test_driver/screenshots_driver.dart) saves each one as a PNG in
// screenshots/, relative to where flutter drive is run:
//
//   cd apps/country_flags
//   flutter drive \
//     --driver integration_test/test_driver/screenshots_driver.dart \
//     --target integration_test/screenshots_test.dart \
//     -d <device id>

import 'package:ff_country_flags/app.dart';
import 'package:ff_country_flags/widgets/answer_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture store screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: CountryFlagsApp()));
    await tester.pumpAndSettle();

    // iOS renders through Metal, which screenshots as blank without this.
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(name);
    }

    Future<void> home() async {
      appRouter.go('/');
      await tester.pumpAndSettle();
    }

    await shot('01_home');

    // Multiple choice: the question, then an answer picked.
    await tester.tap(find.text('Quiz — Multiple Choice'));
    await tester.pumpAndSettle();
    await shot('02_multiple_choice');
    await tester.tap(find.byType(AnswerCard).first);
    await shot('03_multiple_choice_answered');
    await home();

    // Flashcards, then revealed.
    await tester.tap(find.text('Flashcards'));
    await tester.pumpAndSettle();
    await shot('04_flashcard');
    await tester.tap(find.text('Reveal'));
    await shot('05_flashcard_revealed');
    await home();

    // Tricky flags.
    await tester.tap(find.text('Quiz — Tricky Flags'));
    await tester.pumpAndSettle();
    await shot('06_tricky_flags');
    await home();

    // The full list.
    await tester.scrollUntilVisible(
      find.text('List of All Flags'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('List of All Flags'));
    await tester.pumpAndSettle();
    await shot('07_all_flags');
  });
}
