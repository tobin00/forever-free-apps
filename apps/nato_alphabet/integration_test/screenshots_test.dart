// Runs ON the iOS simulator. Navigates through the app and calls
// takeScreenshot() at each screen. The bytes are forwarded to the host-side
// driver (test_driver/screenshots_driver.dart) which saves them as PNG files.
//
// Run via the Codemagic nato-alphabet-screenshots workflow, or locally:
//   cd apps/nato_alphabet
//   flutter drive \
//     --driver integration_test/test_driver/screenshots_driver.dart \
//     --target  integration_test/screenshots_test.dart \
//     -d "iPhone 16 Pro Max"

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nato_alphabet/app.dart';
import 'package:nato_alphabet/models/round_result.dart';
import 'package:nato_alphabet/providers/progress_provider.dart';
import 'package:nato_alphabet/providers/theme_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A believable record for the store pictures: a five-day streak and eleven
/// letters known.
String sampleProgress() {
  final now = DateTime.now();
  final days = [
    for (var i = 4; i >= 0; i--) dayKey(now.subtract(Duration(days: i)))
  ];
  return jsonEncode(ProgressState(
    letters: {
      for (final l in 'ABCDEFHKMOS'.split(''))
        l: const LetterProgress(streak: 3, lastRound: 9, known: true),
      'G': const LetterProgress(streak: 1, lastRound: 9),
    },
    dayStreak: 5,
    bestDayStreak: 5,
    lastPlayedDay: days.last,
    playedDays: days,
    bestScores: const {'letters': 17},
    rounds: 9,
  ).toJson());
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> tapText(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  testWidgets('capture App Store screenshots', (WidgetTester tester) async {
    // ── App setup ────────────────────────────────────────────────────────────
    SharedPreferences.setMockInitialValues({'progress_v1': sampleProgress()});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const NatoAlphabetApp(),
      ),
    );
    await tester.pumpAndSettle();

    // On iOS the Flutter surface is a Metal layer by default, which produces
    // blank screenshots. convertFlutterSurfaceToImage() switches to a
    // UIImage-based renderer that the screenshot mechanism can capture.
    await binding.convertFlutterSurfaceToImage();
    await tester.pump();

    // ── 1. Home: streak, letters known, today's word ─────────────────────────
    await tester.pumpAndSettle();
    await binding.takeScreenshot('01_home');

    // ── 2. Flashcard — question ──────────────────────────────────────────────
    await tapText(tester, 'Flashcards');
    await binding.takeScreenshot('02_flashcard_question');

    // ── 3. Flashcard — revealed and rated ────────────────────────────────────
    await tapText(tester, 'Reveal');
    await tapText(tester, 'Knew it');
    await binding.takeScreenshot('03_flashcard_revealed');
    await tester.tap(find.byTooltip('Quit to home'));
    await tester.pumpAndSettle();

    // ── 4. Today's word — spelled out ────────────────────────────────────────
    await tapText(tester, 'Spell it');
    await tapText(tester, 'Show me');
    await binding.takeScreenshot('04_word_revealed');
    await tester.tap(find.byTooltip('Quit to home'));
    await tester.pumpAndSettle();

    // ── 5. Results after a round ─────────────────────────────────────────────
    appRouter.push('/results',
        extra: const RoundResult(
          kind: 'letters',
          right: 21,
          answered: 24,
          misses: ['Q', 'X', 'J'],
          newlyKnown: ['G', 'P'],
          previousBest: 17,
        ));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('05_results');
    appRouter.pop();
    await tester.pumpAndSettle();

    // ── 6. A to Z ────────────────────────────────────────────────────────────
    await tapText(tester, 'Learn A to Z');
    await binding.takeScreenshot('06_reference');
    appRouter.pop();
    await tester.pumpAndSettle();

    // ── 7. Home in dark mode ─────────────────────────────────────────────────
    ProviderScope.containerOf(tester.element(find.byType(NatoAlphabetApp)))
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    // Home keeps its scroll position from opening A to Z; back to the top.
    await tester.fling(
        find.byType(Scrollable).first, const Offset(0, 3000), 5000);
    await tester.pumpAndSettle();
    await binding.takeScreenshot('07_home_dark');
  },
      // Screenshots take longer than the default 10-second timeout.
      timeout: const Timeout(Duration(minutes: 3)));
}
