// Renders every screen at small-phone, phone, landscape and tablet sizes, in
// both looks and both brightnesses, and with very large text. A layout
// overflow is reported as a Flutter error, which fails the test.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ff_country_flags/app.dart';
import 'package:ff_country_flags/models/mc_quiz_state.dart';
import 'package:ff_country_flags/models/quiz_result.dart';
import 'package:ff_country_flags/widgets/answer_card.dart';

const sizes = {
  'small phone': Size(320, 568),
  'phone portrait': Size(390, 844),
  'phone landscape': Size(844, 390),
  'tablet portrait': Size(820, 1180),
  'tablet landscape': Size(1366, 1024),
};

final sampleResult = QuizResult(
  title: 'Daily journey',
  right: 8,
  wrong: 2,
  bestStreak: 6,
  score: 1800,
  misses: const [Miss('TD', 'RO'), Miss('MC', 'ID')],
  newStamps: const ['JP', 'IT', 'SE'],
  againRoute: '/daily',
);

final routes = <String, Object?>{
  '/': null,
  '/flashcards': null,
  '/multiple-choice': null,
  '/typing': null,
  '/daily': null,
  '/tricky-flags': null,
  '/custom-config': null,
  '/reference': null,
  '/settings': null,
  '/flag/FR': null,
  '/quiz-results': sampleResult,
};

Future<void> pumpAt(
  WidgetTester tester, {
  required Size size,
  required String style,
  required String theme,
  required String route,
  Object? extra,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues({
    'appStyle': style,
    'themeMode': theme,
    'mistakes': ['FR', 'DE'],
  });
  appRouter.go('/'); // the router is app-global: reset it each case
  await tester.pumpWidget(ProviderScope(key: UniqueKey(), child: const CountryFlagsApp()));
  await tester.pump(const Duration(milliseconds: 100));
  appRouter.go(route, extra: extra);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  for (final style in ['atlas', 'arcade']) {
    for (final theme in ['light', 'dark']) {
      for (final size in sizes.entries) {
        testWidgets('$style $theme: every screen lays out on ${size.key}', (tester) async {
          for (final r in routes.entries) {
            await pumpAt(tester,
                size: size.value, style: style, theme: theme, route: r.key, extra: r.value);
          }
        });
      }
    }
  }

  for (final style in ['atlas', 'arcade']) {
    testWidgets('$style: large text on a phone', (tester) async {
      for (final r in routes.entries) {
        await pumpAt(tester,
            size: const Size(390, 844),
            style: style,
            theme: 'light',
            route: r.key,
            extra: r.value,
            textScale: 2);
      }
    });
  }

  testWidgets('a quiz answer and a flashcard flip lay out', (tester) async {
    for (final style in ['atlas', 'arcade']) {
      for (final size in [const Size(320, 568), const Size(1366, 1024)]) {
        await pumpAt(tester, size: size, style: style, theme: 'light', route: '/multiple-choice');
        await tester.tap(find.byType(AnswerCard).first);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(seconds: 2));

        await pumpAt(tester, size: size, style: style, theme: 'dark', route: '/flashcards');
        await tester.tap(find.text('Tap to flip'));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('Knew it'.toUpperCase()).evaluate().isNotEmpty ||
            find.text('Knew it').evaluate().isNotEmpty, isTrue);
      }
    }
  });
}
