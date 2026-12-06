// Renders every screen, in its main states, at small-phone, phone and tablet
// sizes, in light and dark, and with very large text. A layout overflow is
// reported as a Flutter error, which fails the test.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nato_alphabet/models/round_result.dart';
import 'package:nato_alphabet/providers/letter_quiz_provider.dart';
import 'package:nato_alphabet/providers/voice_quiz_provider.dart';
import 'package:nato_alphabet/providers/word_quiz_provider.dart';

import 'providers/voice_offline_test.dart' show fakeIphoneWithoutOfflineSpeech;
import 'support/pump_app.dart';

// Phones are locked to portrait (lib/main.dart), so no phone landscape case.
const sizes = {
  'smallest phone': Size(320, 568),
  'small phone': Size(360, 640),
  'phone': Size(390, 844),
  'tablet portrait': Size(1024, 1366),
  'tablet landscape': Size(1366, 1024),
};

const sampleResult = RoundResult(
  kind: 'letters',
  right: 19,
  answered: 24,
  misses: ['Q', 'X', 'J', 'K', 'V'],
  newlyKnown: ['A', 'B', 'C'],
  previousBest: 17,
);

/// A screen and, optionally, something to do on it before checking.
class Case {
  final String route;
  final Object? extra;
  final Future<void> Function(WidgetTester, ProviderContainer)? act;
  const Case(this.route, {this.extra, this.act});
}

Future<void> _tap(WidgetTester tester, String label) async {
  final f = find.text(label);
  await tester.ensureVisible(f.first);
  await tester.pump();
  await tester.tap(f.first);
  await settle(tester);
}

final cases = <String, Case>{
  'home': const Case('/'),
  'reference': const Case('/reference'),
  'flashcard': const Case('/letter-quiz'),
  'flashcard revealed and rated': Case('/letter-quiz', act: (t, c) async {
    c.read(letterQuizProvider.notifier).reveal();
    await settle(t);
    c.read(letterQuizProvider.notifier).rate(knewIt: false);
    await settle(t);
  }),
  'word': const Case('/word-quiz'),
  'word revealed and checked': Case('/word-quiz', act: (t, c) async {
    // The longest words are the hardest to fit.
    c.read(wordQuizProvider.notifier).startDaily('CONVERSATION');
    await settle(t);
    c.read(wordQuizProvider.notifier).reveal();
    await settle(t);
    c.read(wordQuizProvider.notifier).check(gotItAll: true);
    await settle(t);
  }),
  'voice': const Case('/voice-quiz'),
  'results': const Case('/results', extra: sampleResult),
  'results, nothing rated': const Case('/results',
      extra: RoundResult(kind: 'letters', right: 0, answered: 0)),
  'settings': const Case('/settings'),
  'about': const Case('/about'),
};

void main() {
  for (final size in sizes.entries) {
    for (final c in cases.entries) {
      testWidgets('${c.key} fits on ${size.key}', (tester) async {
        final container = await pumpApp(tester,
            route: c.value.route, extra: c.value.extra, size: size.value);
        await c.value.act?.call(tester, container);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final c in cases.entries) {
    testWidgets('${c.key} fits in dark mode', (tester) async {
      final container = await pumpApp(tester,
          route: c.value.route,
          extra: c.value.extra,
          size: const Size(360, 640),
          dark: true);
      await c.value.act?.call(tester, container);
      expect(tester.takeException(), isNull);
    });

    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(1024, 1366),
    ]) {
      testWidgets('${c.key} fits with very large text at $size',
          (tester) async {
        final container = await pumpApp(tester,
            route: c.value.route,
            extra: c.value.extra,
            size: size,
            textScale: 2);
        await c.value.act?.call(tester, container);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a full flashcard round reaches Results on a small phone',
      (tester) async {
    await pumpApp(tester,
        route: '/letter-quiz', size: const Size(320, 568), textScale: 1.5);
    for (var i = 0; i < 26; i++) {
      await _tap(tester, 'Reveal');
      await _tap(tester, i.isEven ? 'Knew it' : 'Not yet');
      await _tap(tester, 'Next');
    }
    // 13 of 26 is under 60%.
    expect(find.text('Static on the line.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 640), 2.0),
  ]) {
    testWidgets('the offline-speech question fits at $size, text x$scale',
        (tester) async {
      fakeIphoneWithoutOfflineSpeech();
      final c = await pumpApp(tester,
          route: '/voice-quiz',
          size: size,
          textScale: scale,
          prefs: {'voice_quiz_enabled': true});
      await c.read(voiceQuizProvider.notifier).startListening();
      await settle(tester);
      expect(find.text('Use online recognition'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
