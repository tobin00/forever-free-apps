import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nato_alphabet/app.dart';

import 'support/pump_app.dart';

void main() {
  testWidgets('the app opens on Home with its name and the four modes',
      (tester) async {
    await pumpApp(tester);
    expect(find.text(appName), findsOneWidget);
    for (final mode in [
      'Flashcards',
      'Spell a word',
      'Say it out loud',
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
}
