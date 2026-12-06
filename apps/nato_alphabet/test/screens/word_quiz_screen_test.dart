import 'package:flutter_test/flutter_test.dart';

import 'package:nato_alphabet/data/nato_alphabet.dart';
import 'package:nato_alphabet/providers/word_quiz_provider.dart';

import '../support/pump_app.dart';

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).first);
  await tester.pump();
  await tester.tap(find.text(label).first);
  await settle(tester);
}

void main() {
  testWidgets('Show me and Next are always visible', (tester) async {
    await pumpApp(tester, route: '/word-quiz');
    expect(find.text('Show me'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('the word is on screen', (tester) async {
    final c = await pumpApp(tester, route: '/word-quiz');
    expect(find.text(c.read(wordQuizProvider).currentWord), findsOneWidget);
  });

  testWidgets('Show me spells the word in code, Next clears it',
      (tester) async {
    final c = await pumpApp(tester, route: '/word-quiz');
    final word = c.read(wordQuizProvider).currentWord;
    final firstCode = NatoData.lookup[word[0]]!;
    expect(find.text(firstCode), findsNothing);
    await tapText(tester, 'Show me');
    expect(find.text(firstCode), findsWidgets);
    expect(find.text('Got it all'), findsOneWidget);

    await tapText(tester, 'Next');
    expect(find.text('Got it all'), findsNothing);
    expect(find.text('Word 2'), findsOneWidget);
  });

  testWidgets('Got it all shows the feedback', (tester) async {
    await pumpApp(tester, route: '/word-quiz');
    await tapText(tester, 'Show me');
    await tapText(tester, 'Got it all');
    expect(find.text('Logged it!'), findsOneWidget);
  });
}
