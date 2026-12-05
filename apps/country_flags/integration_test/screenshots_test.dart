// Store screenshots. Runs on a device or emulator; the host-side driver
// (test_driver/screenshots_driver.dart) saves each one as a PNG in
// screenshots/, relative to where flutter drive is run:
//
//   cd apps/country_flags
//   flutter drive \
//     --driver integration_test/test_driver/screenshots_driver.dart \
//     --target integration_test/screenshots_test.dart \
//     -d <device id>

import 'dart:convert';

import 'package:ff_country_flags/app.dart';
import 'package:ff_country_flags/providers/progress_provider.dart';
import 'package:ff_country_flags/providers/settings_provider.dart';
import 'package:ff_country_flags/theme/flags_theme.dart';
import 'package:ff_country_flags/widgets/answer_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture store screenshots', (tester) async {
    // A passport part-way through, so the map and stamps show real progress.
    final now = DateTime.now().millisecondsSinceEpoch;
    final flags = <String, dynamic>{};
    final sample = [
      'FR', 'DE', 'IT', 'ES', 'PT', 'GB', 'IE', 'NL', 'BE', 'SE', 'NO', 'FI', 'PL', 'GR', 'CH', 'AT',
      'JP', 'CN', 'IN', 'KR', 'TH', 'VN', 'TR', 'SA', 'BR', 'AR', 'CA', 'US', 'MX', 'CL', 'PE',
      'ZA', 'EG', 'KE', 'NG', 'MA', 'GH', 'ET', 'AU', 'NZ', 'FJ',
    ];
    for (final (i, iso) in sample.indexed) {
      flags[iso] = {'s': 3, 'l': i, 'm': now - i * 3600 * 1000};
    }
    final today = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'progress_v1': jsonEncode({
        'flags': flags,
        'dayStreak': 7,
        'bestDayStreak': 7,
        'lastPlayedDay': dayKey(today),
      }),
      'mistakes': ['TD', 'MC', 'ID', 'RO'],
    });
    await tester.pumpWidget(const ProviderScope(child: CountryFlagsApp()));
    await tester.pumpAndSettle();

    // iOS renders through Metal, which screenshots as blank without this.
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(name);
    }

    Future<void> go(String route) async {
      appRouter.go(route);
      await tester.pumpAndSettle();
    }

    await shot('01_home');

    // A flashcard, then its story.
    await go('/flashcards');
    await shot('02_flashcard');
    await tester.tap(find.text('Tap to flip'));
    await shot('03_flashcard_story');

    // The daily set: a question, then answered.
    await go('/daily');
    await shot('04_daily_question');
    await tester.tap(find.byType(AnswerCard).first);
    await tester.pump(const Duration(seconds: 2));
    await shot('05_daily_answered');

    // A flag page from the A to Z list.
    await go('/flag/JP');
    await shot('06_flag_page');

    // The Arcade look.
    final container = ProviderScope.containerOf(tester.element(find.byType(CountryFlagsApp)));
    await container.read(appStyleProvider.notifier).setStyle(AppStyle.arcade);
    await go('/');
    await shot('07_arcade_home');
  });
}
