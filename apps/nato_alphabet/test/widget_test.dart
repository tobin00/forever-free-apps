import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nato_alphabet/app.dart';

import 'package:nato_alphabet/providers/letter_quiz_provider.dart';
import 'package:nato_alphabet/providers/word_quiz_provider.dart';
import 'package:nato_alphabet/widgets/word_reveal_animation.dart';

import 'support/pump_app.dart';

void main() {
  testWidgets('the app opens on Home with its name and the four modes',
      (tester) async {
    await pumpApp(tester);
    expect(find.text(appName), findsOneWidget);
    for (final mode in [
      'Flashcards',
      'Spell a word',
      'Say it!',
      'Learn A to Z'
    ]) {
      expect(find.text(mode), findsOneWidget);
    }
  });

  testWidgets('each mode opens from Home and back returns Home',
      (tester) async {
    await pumpApp(tester, size: const Size(390, 844));
    for (final (mode, marker) in [
      ('Flashcards', 'Reveal'),
      ('Spell a word', 'Show me'),
      ('Learn A to Z', 'Alfa'),
    ]) {
      await tester.ensureVisible(find.text(mode));
      await tester.tap(find.text(mode));
      await settle(tester);
      expect(find.text(marker), findsWidgets, reason: mode);
      appRouter.pop();
      await settle(tester);
      expect(find.text(appName), findsOneWidget);
    }
  });

  testWidgets("today's word opens the word quiz on that word", (tester) async {
    await pumpApp(tester, size: const Size(390, 844));
    final start = find.text('Spell it');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await settle(tester);
    expect(find.text("Today's word"), findsOneWidget);
  });

  testWidgets('a finished flashcard round reopens from Home as a new round',
      (tester) async {
    final c = await pumpApp(tester, size: const Size(390, 844));
    final n = c.read(letterQuizProvider.notifier);
    for (var i = 0; i < 26; i++) {
      n.next();
    }
    expect(c.read(letterQuizProvider).isComplete, true);
    await tester.ensureVisible(find.text('Flashcards'));
    await tester.tap(find.text('Flashcards'));
    await settle(tester);
    expect(c.read(letterQuizProvider).isComplete, false);
    expect(find.text('Reveal'), findsOneWidget);
  });

  testWidgets('Show me plays the spelling in line by line', (tester) async {
    final c = await pumpApp(tester, route: '/word-quiz');
    final word = c.read(wordQuizProvider).currentWord;
    await tester.tap(find.text('Show me'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final fades = tester
        .widgetList<FadeTransition>(find.descendant(
            of: find.byType(WordRevealAnimation),
            matching: find.byType(FadeTransition)))
        .toList();
    expect(fades, hasLength(word.length));
    // Partway in: the first line is still fading in.
    expect(fades.first.opacity.value, lessThan(1));
    await settle(tester);
    expect(fades.last.opacity.value, 1);
  });
}
