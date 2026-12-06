import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nato_alphabet/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> tapText(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  testWidgets('Full flow: Home, flashcards, a word, A to Z', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Lands on Home.
    expect(find.text('Say the Alphabet'), findsOneWidget);

    // Flashcards: reveal, rate, next.
    await tapText(tester, 'Flashcards');
    expect(find.text('Reveal'), findsOneWidget);
    await tapText(tester, 'Reveal');
    await tapText(tester, 'Knew it');
    expect(find.text('Logged it!'), findsOneWidget);
    await tapText(tester, 'Next');
    expect(find.textContaining('2 of 26'), findsOneWidget);
    await tester.tap(find.byTooltip('Quit to home'));
    await tester.pumpAndSettle();

    // Spell a word: show the spelling, then the next word.
    await tapText(tester, 'Spell a word');
    await tapText(tester, 'Show me');
    expect(find.text('Got it all'), findsOneWidget);
    await tapText(tester, 'Next');
    expect(find.text('Got it all'), findsNothing);
    await tester.tap(find.byTooltip('Quit to home'));
    await tester.pumpAndSettle();

    // A to Z.
    await tapText(tester, 'Learn A to Z');
    expect(find.text('Alfa'), findsOneWidget);
  });
}
