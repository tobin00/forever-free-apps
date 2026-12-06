import 'package:flutter_test/flutter_test.dart';

import 'package:nato_alphabet/providers/letter_quiz_provider.dart';
import 'package:nato_alphabet/providers/progress_provider.dart';

import '../support/pump_app.dart';

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).first);
  await tester.pump();
  await tester.tap(find.text(label).first);
  await settle(tester);
}

void main() {
  testWidgets('Reveal and Next are always visible, with the count',
      (tester) async {
    await pumpApp(tester, route: '/letter-quiz');
    expect(find.text('Reveal'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.textContaining('1 of 26'), findsOneWidget);
  });

  testWidgets('Reveal shows the code word, then the self-check',
      (tester) async {
    final c = await pumpApp(tester, route: '/letter-quiz');
    final word = c.read(letterQuizProvider).currentNatoWord!;
    expect(find.text(word), findsNothing);
    await tapText(tester, 'Reveal');
    expect(find.text(word), findsOneWidget);
    expect(find.text('Knew it'), findsOneWidget);
    expect(find.text('Not yet'), findsOneWidget);
  });

  testWidgets('Knew it logs the letter and shows feedback', (tester) async {
    final c = await pumpApp(tester, route: '/letter-quiz');
    final letter = c.read(letterQuizProvider).currentLetter!;
    await tapText(tester, 'Reveal');
    await tapText(tester, 'Knew it');
    expect(find.text('Logged it!'), findsOneWidget);
    expect(c.read(progressProvider).letters[letter]?.streak, 1);
  });

  testWidgets('Next advances to the next card', (tester) async {
    await pumpApp(tester, route: '/letter-quiz');
    await tapText(tester, 'Next');
    expect(find.textContaining('2 of 26'), findsOneWidget);
  });

  testWidgets('the last Next opens Results, and Go again restarts',
      (tester) async {
    final c = await pumpApp(tester, route: '/letter-quiz');
    for (var i = 0; i < 26; i++) {
      await tapText(tester, 'Reveal');
      await tapText(tester, 'Knew it');
      await tapText(tester, 'Next');
    }
    expect(find.text('Loud and clear.'), findsOneWidget);
    expect(c.read(progressProvider).bestScores['letters'], 26);
    await tapText(tester, 'Go again');
    expect(find.textContaining('1 of 26'), findsOneWidget);
    expect(c.read(letterQuizProvider).ratings, isEmpty);
  });

  testWidgets('skipping every card still reaches Results', (tester) async {
    await pumpApp(tester, route: '/letter-quiz');
    for (var i = 0; i < 26; i++) {
      await tapText(tester, 'Next');
    }
    expect(find.text('All 26 cards seen.'), findsOneWidget);
  });
}
