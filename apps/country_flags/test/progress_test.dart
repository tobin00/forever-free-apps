import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ff_country_flags/providers/flashcard_provider.dart';
import 'package:ff_country_flags/providers/multiple_choice_quiz_provider.dart';
import 'package:ff_country_flags/providers/progress_provider.dart';

void main() {
  late ProviderContainer container;
  ProgressNotifier notifier() => container.read(progressProvider.notifier);
  ProgressState state() => container.read(progressProvider);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clock = () => DateTime(2026, 12, 5, 10);
    container = ProviderContainer();
  });
  tearDown(() {
    container.dispose();
    clock = DateTime.now;
  });

  group('mastery', () {
    test('three right answers in different sessions master a flag', () async {
      expect(await notifier().record('FR', correct: true, session: 1), isFalse);
      expect(await notifier().record('FR', correct: true, session: 2), isFalse);
      expect(state().isMastered('FR'), isFalse);
      expect(await notifier().record('FR', correct: true, session: 3), isTrue);
      expect(state().isMastered('FR'), isTrue);
      expect(state().masteredCount, 1);
      expect(state().masteredIn('Europe'), 1);
    });

    test('repeats in one session count once', () async {
      for (var i = 0; i < 5; i++) {
        await notifier().record('JP', correct: true, session: 7);
      }
      expect(state().flags['JP']!.streak, 1);
      expect(state().isMastered('JP'), isFalse);
    });

    test('a miss resets the run but keeps an earned stamp', () async {
      await notifier().record('IT', correct: true, session: 1);
      await notifier().record('IT', correct: true, session: 2);
      await notifier().record('IT', correct: false, session: 3);
      expect(state().flags['IT']!.streak, 0);
      for (final s in [4, 5, 6]) {
        await notifier().record('IT', correct: true, session: s);
      }
      expect(state().isMastered('IT'), isTrue);
      await notifier().record('IT', correct: false, session: 7);
      expect(state().isMastered('IT'), isTrue);
      expect(state().flags['IT']!.streak, 0);
    });

    test('progress survives a restart', () async {
      for (final s in [1, 2, 3]) {
        await notifier().record('SE', correct: true, session: s);
      }
      container.dispose();
      container = ProviderContainer();
      container.read(progressProvider);
      await Future<void>.delayed(Duration.zero);
      await notifier().record('NO', correct: true, session: 9);
      expect(state().isMastered('SE'), isTrue);
    });
  });

  group('day streak', () {
    test('counts consecutive days and lapses after a gap', () async {
      await notifier().record('FR', correct: true, session: 1);
      expect(state().currentDayStreak(clock()), 1);
      clock = () => DateTime(2026, 12, 6, 9);
      await notifier().record('FR', correct: false, session: 2);
      expect(state().currentDayStreak(clock()), 2);
      // A whole day missed: the streak shows as lapsed, then restarts.
      clock = () => DateTime(2026, 12, 8, 9);
      expect(state().currentDayStreak(clock()), 0);
      await notifier().record('FR', correct: true, session: 3);
      expect(state().currentDayStreak(clock()), 1);
      expect(state().bestDayStreak, 2);
    });
  });

  group('daily set', () {
    test('is the same all day and changes the next day', () {
      final a = dailyQuestions(DateTime(2026, 12, 5, 8));
      final b = dailyQuestions(DateTime(2026, 12, 5, 22));
      final c = dailyQuestions(DateTime(2026, 12, 6, 8));
      expect(a.length, dailyCount);
      expect([for (final q in a) q.correct.isoCode], [for (final q in b) q.correct.isoCode]);
      expect([for (final q in a) q.correct.isoCode], isNot([for (final q in c) q.correct.isoCode]));
      for (final q in a) {
        expect(q.options.length, 4);
        expect(q.options.toSet().length, 4);
        expect(q.options, contains(q.correct));
      }
    });

    test('finishing it is remembered for the day', () async {
      await notifier().completeDaily(right: 8, total: 10);
      expect(state().dailyDoneOn(clock()), isTrue);
      expect(state().dailyDoneOn(DateTime(2026, 12, 6)), isFalse);
    });
  });

  group('flashcards', () {
    test('knew-it cards leave; practise cards come back later', () {
      final n = container.read(flashcardProvider.notifier);
      final first = container.read(flashcardProvider).currentCountry;
      n.practiseAgain();
      final s = container.read(flashcardProvider);
      expect(s.queue.indexOf(first), practiseGap);
      expect(s.practised, {first.isoCode});
      n.knewIt();
      expect(container.read(flashcardProvider).knew, 1);
      expect(container.read(flashcardProvider).queue.length, s.total - 1);
    });
  });
}
