import 'package:flutter_test/flutter_test.dart';

import '../support/container.dart';
import 'package:nato_alphabet/providers/progress_provider.dart';
import 'package:nato_alphabet/providers/word_quiz_provider.dart';

void main() {
  test('initial state: has a word, not revealed', () async {
    final container = await makeContainer();
    final state = container.read(wordQuizProvider);

    expect(state.currentWord, isNotEmpty);
    expect(state.isRevealed, false);
  });

  test('reveal sets isRevealed to true', () async {
    final container = await makeContainer();
    container.read(wordQuizProvider.notifier).reveal();
    expect(container.read(wordQuizProvider).isRevealed, true);
  });

  test('next changes word and clears reveal', () async {
    final container = await makeContainer();
    final notifier = container.read(wordQuizProvider.notifier);
    final firstWord = container.read(wordQuizProvider).currentWord;

    notifier.reveal();
    // Call next several times to ensure we get a different word eventually
    String? newWord;
    for (int i = 0; i < 10; i++) {
      notifier.next();
      newWord = container.read(wordQuizProvider).currentWord;
      if (newWord != firstWord) break;
    }

    expect(container.read(wordQuizProvider).isRevealed, false);
    expect(newWord, isNotEmpty);
  });

  test('no repeated words in 20 consecutive nexts', () async {
    final container = await makeContainer();
    final notifier = container.read(wordQuizProvider.notifier);
    final seen = <String>{};

    for (int i = 0; i < 20; i++) {
      final word = container.read(wordQuizProvider).currentWord;
      expect(seen.contains(word), false, reason: 'Word "$word" was repeated');
      seen.add(word);
      notifier.next();
    }
  });

  test('reveal is idempotent (second call has no effect)', () async {
    final container = await makeContainer();
    final notifier = container.read(wordQuizProvider.notifier);
    notifier.reveal();
    notifier.reveal();
    expect(container.read(wordQuizProvider).isRevealed, true);
  });

  test('Got it all counts each letter once and completes the daily word',
      () async {
    final container = await makeContainer();
    final notifier = container.read(wordQuizProvider.notifier);
    final today = dailyWord(clock());
    notifier.startDaily(today);
    expect(container.read(wordQuizProvider).isDaily, isTrue);
    notifier.check(gotItAll: true); // ignored before a reveal
    expect(container.read(wordQuizProvider).checked, isNull);

    notifier.reveal();
    notifier.check(gotItAll: true);
    final progress = container.read(progressProvider);
    expect(progress.dailyDoneOn(clock()), isTrue);
    for (final l in today.split('').toSet()) {
      expect(progress.letters[l]?.streak, 1, reason: l);
    }
  });

  test('Missed some records nothing', () async {
    final container = await makeContainer();
    final notifier = container.read(wordQuizProvider.notifier);
    notifier.reveal();
    notifier.check(gotItAll: false);
    expect(container.read(wordQuizProvider).checked, isFalse);
    expect(container.read(progressProvider).letters, isEmpty);
  });

  test('Next after the daily word goes back to random words', () async {
    final container = await makeContainer();
    final notifier = container.read(wordQuizProvider.notifier);
    notifier.startDaily('ALPHA');
    notifier.next();
    expect(container.read(wordQuizProvider).isDaily, isFalse);
  });

  test(
      "'Got it all' on today's word counts each letter once and marks the "
      'day done', () async {
    final c = await makeContainer();
    final n = c.read(wordQuizProvider.notifier);
    n.startDaily('MOTTO');
    n.reveal();
    n.check(gotItAll: true);
    final p = c.read(progressProvider);
    expect(p.letters.keys.toSet(), {'M', 'O', 'T'});
    expect(p.letters.values.every((l) => l.streak == 1), true);
    expect(p.dailyDoneOn(clock()), true);
    expect(p.rounds, 1);
  });

  test('Start over keeps counting rounds, so an open round stays distinct',
      () async {
    final c = await makeContainer();
    final progress = c.read(progressProvider.notifier);
    progress.newRound();
    progress.newRound();
    progress.reset();
    expect(c.read(progressProvider).rounds, 2);
    expect(c.read(progressProvider).knownCount, 0);
    expect(progress.newRound(), 3);
  });
}
