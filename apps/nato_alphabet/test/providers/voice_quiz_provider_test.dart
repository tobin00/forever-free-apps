import 'package:flutter_test/flutter_test.dart';

import '../support/container.dart';
import 'package:nato_alphabet/providers/voice_quiz_provider.dart';

void main() {
  test('initial state: initializing, index 0, not complete, no heardWord',
      () async {
    final container = await makeContainer();
    final state = container.read(voiceQuizProvider);

    expect(state.status, VoiceQuizStatus.initializing);
    expect(state.currentIndex, 0);
    expect(state.isComplete, false);
    expect(state.heardWord, isNull);
    expect(state.currentLetter, isNotNull);
    expect(state.total, 26);
  });

  test('progress starts at 1', () async {
    final container = await makeContainer();
    expect(container.read(voiceQuizProvider).progress, 1);
  });

  test('next advances index, sets status to idle, clears heardWord', () async {
    final container = await makeContainer();
    container.read(voiceQuizProvider.notifier).next();
    final state = container.read(voiceQuizProvider);
    expect(state.currentIndex, 1);
    expect(state.status, VoiceQuizStatus.idle);
    expect(state.heardWord, isNull);
  });

  test('next is a no-op when complete', () async {
    final container = await makeContainer();
    final notifier = container.read(voiceQuizProvider.notifier);
    for (int i = 0; i < 26; i++) {
      notifier.next();
    }
    expect(container.read(voiceQuizProvider).isComplete, true);
    notifier.next(); // should not throw or advance
    expect(container.read(voiceQuizProvider).currentIndex, 26);
  });

  test('cycles through all 26 unique letters', () async {
    final container = await makeContainer();
    final notifier = container.read(voiceQuizProvider.notifier);
    final seen = <String>{};

    for (int i = 0; i < 26; i++) {
      final letter = container.read(voiceQuizProvider).currentLetter;
      expect(letter, isNotNull);
      seen.add(letter!);
      notifier.next();
    }

    expect(seen.length, 26);
    expect(container.read(voiceQuizProvider).isComplete, true);
  });

  test('restart resets index to 0, status to idle, clears heardWord', () async {
    final container = await makeContainer();
    final notifier = container.read(voiceQuizProvider.notifier);
    notifier.next();
    notifier.next();
    notifier.restart();

    final state = container.read(voiceQuizProvider);
    expect(state.currentIndex, 0);
    expect(state.status, VoiceQuizStatus.idle);
    expect(state.heardWord, isNull);
    expect(state.isComplete, false);
  });

  test('restart reshuffles — new run has all 26 unique letters', () async {
    final container = await makeContainer();
    final notifier = container.read(voiceQuizProvider.notifier);
    notifier.restart();

    final seen = <String>{};
    for (int i = 0; i < 26; i++) {
      seen.add(container.read(voiceQuizProvider).currentLetter!);
      notifier.next();
    }
    expect(seen.length, 26);
  });

  group('isVoiceMatch', () {
    test('accepts the code word in any case, with punctuation', () {
      expect(isVoiceMatch('A', 'Alfa'), isTrue);
      expect(isVoiceMatch('A', 'alpha.'), isTrue);
      expect(isVoiceMatch('X', 'X-ray'), isTrue);
      expect(isVoiceMatch('X', 'x ray'), isTrue);
      expect(isVoiceMatch('J', 'Juliet!'), isTrue);
    });

    test('accepts the word inside a short phrase', () {
      expect(isVoiceMatch('B', 'uh bravo'), isTrue);
      expect(isVoiceMatch('X', 'it is x ray'), isTrue);
    });

    test('accepts common spellings the recognizer returns', () {
      expect(isVoiceMatch('W', 'whisky'), isTrue);
      expect(isVoiceMatch('M', 'mic'), isTrue);
      expect(isVoiceMatch('C', 'Charley'), isTrue);
    });

    test('rejects the wrong word', () {
      expect(isVoiceMatch('A', 'bravo'), isFalse);
      expect(isVoiceMatch('Z', ''), isFalse);
      expect(isVoiceMatch('?', 'alfa'), isFalse);
    });
  });
}
