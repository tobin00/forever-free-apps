import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ff_country_flags/models/custom_quiz_config.dart';
import 'package:ff_country_flags/models/mc_quiz_state.dart';
import 'package:ff_country_flags/providers/flashcard_provider.dart';
import 'package:ff_country_flags/providers/multiple_choice_quiz_provider.dart';
import 'package:ff_country_flags/providers/saved_quiz.dart';
import 'package:ff_country_flags/providers/typing_quiz_provider.dart';

/// Lets the fire-and-forget saves finish.
Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    container = ProviderContainer();
  });
  tearDown(() => container.dispose());

  group('multiple choice', () {
    test('saves after each answer and restores the same place', () async {
      final n = container.read(multipleChoiceQuizProvider.notifier);
      final first = container.read(multipleChoiceQuizProvider);
      n.answer(first.currentQuestion.correct.isoCode);
      n.next();
      final wrongPick = container
          .read(multipleChoiceQuizProvider)
          .currentQuestion
          .options
          .firstWhere((c) =>
              c.isoCode !=
              container.read(multipleChoiceQuizProvider).currentQuestion.correct.isoCode);
      n.answer(wrongPick.isoCode);
      await settle();

      final saved = await SavedQuizStore.load(SavedQuizStore.multipleChoice);
      expect(saved, isNotNull);
      final restored = MCQuizState.fromJson(saved!);
      final live = container.read(multipleChoiceQuizProvider);
      expect(restored.currentIndex, 1);
      expect(restored.rightCount, 1);
      expect(restored.wrongCount, 1);
      expect(restored.selectedIsoCode, wrongPick.isoCode);
      expect(restored.total, 197);
      expect([for (final q in restored.questions) q.correct.isoCode],
          [for (final q in live.questions) q.correct.isoCode]);
      expect(restored.misses.single.pickedIso, wrongPick.isoCode);

      // A new round picks it up where it was left.
      container.invalidate(multipleChoiceQuizProvider);
      container.read(multipleChoiceQuizProvider.notifier).restore(restored);
      expect(container.read(multipleChoiceQuizProvider).currentIndex, 1);
      expect(container.read(multipleChoiceQuizProvider).answeredCount, 2);
    });

    test('clearSaved forgets the round', () async {
      final n = container.read(multipleChoiceQuizProvider.notifier);
      n.answer(container.read(multipleChoiceQuizProvider).currentQuestion.correct.isoCode);
      await settle();
      expect(await SavedQuizStore.load(SavedQuizStore.multipleChoice), isNotNull);
      await n.clearSaved();
      expect(await SavedQuizStore.load(SavedQuizStore.multipleChoice), isNull);
    });

    test('a finished round is no longer saved', () async {
      container.read(customQuizConfigProvider.notifier).update(
          const CustomQuizConfig(countryCount: 2, region: 'Europe'));
      final n = container.read(customQuizProvider.notifier);
      for (var i = 0; i < 2; i++) {
        n.answer(container.read(customQuizProvider).currentQuestion.correct.isoCode);
        await settle();
        expect(await SavedQuizStore.load(SavedQuizStore.custom), isNotNull);
        n.next();
      }
      await settle();
      expect(container.read(customQuizProvider).isComplete, isTrue);
      expect(await SavedQuizStore.load(SavedQuizStore.custom), isNull);
    });

    test('a custom round saves its settings', () async {
      container.read(customQuizConfigProvider.notifier).update(const CustomQuizConfig(
          countryCount: 5, region: 'Asia', direction: QuizDirection.nameToFlag));
      final n = container.read(customQuizProvider.notifier);
      n.answer(container.read(customQuizProvider).currentQuestion.correct.isoCode);
      await settle();
      final saved = (await SavedQuizStore.load(SavedQuizStore.custom))!;
      final config = CustomQuizConfig.fromJson(
          (saved['config'] as Map).cast<String, dynamic>());
      expect(config.region, 'Asia');
      expect(config.countryCount, 5);
      expect(config.direction, QuizDirection.nameToFlag);
    });

    test('a save naming an unknown country is rejected', () {
      expect(
        () => MCQuizState.fromJson({
          'questions': [
            {'c': 'ZZ', 'o': ['ZZ'], 'f': true}
          ],
          'index': 0,
          'right': 0,
          'wrong': 0,
        }),
        throwsFormatException,
      );
    });
  });

  test('typing saves and restores', () async {
    final n = container.read(typingQuizProvider.notifier);
    n.submit(container.read(typingQuizProvider).currentCountry.name);
    n.next();
    n.submit('not a country');
    await settle();
    final restored =
        TypingQuizState.fromJson((await SavedQuizStore.load(SavedQuizStore.typing))!);
    expect(restored.currentIndex, 1);
    expect(restored.rightCount, 1);
    expect(restored.wrongCount, 1);
    expect(restored.status, TypingAnswerStatus.wrong);
    expect(restored.misses.single.$2, 'not a country');
  });

  group('flashcards', () {
    test('still practising counts down and known counts up', () {
      final n = container.read(flashcardProvider.notifier);
      expect(container.read(flashcardProvider).stillPractising, 197);
      n.practiseAgain();
      expect(container.read(flashcardProvider).stillPractising, 197);
      expect(container.read(flashcardProvider).knew, 0);
      n.knewIt();
      expect(container.read(flashcardProvider).stillPractising, 196);
      expect(container.read(flashcardProvider).knew, 1);
    });

    test('the deck saves and restores', () async {
      final n = container.read(flashcardProvider.notifier);
      n.knewIt();
      n.practiseAgain();
      await settle();
      final live = container.read(flashcardProvider);
      final restored =
          FlashcardState.fromJson((await SavedQuizStore.load(SavedQuizStore.flashcards))!);
      expect(restored.knew, 1);
      expect(restored.stillPractising, 196);
      expect(restored.practised, live.practised);
      expect([for (final c in restored.queue) c.isoCode],
          [for (final c in live.queue) c.isoCode]);
    });
  });
}
