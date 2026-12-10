import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nato_alphabet/data/nato_alphabet.dart';
import 'package:nato_alphabet/providers/voice_quiz_provider.dart';

import '../support/container.dart';

const _channel = MethodChannel('plugin.csdcorp.com/speech_to_text');

/// A recognizer that starts and listens without complaint.
void fakeRecognizer() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (call) async => true);
  addTearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, null));
}

/// Sends a call from the "native" side, the way Android's recognizer does.
Future<void> fromNative(String method, Object? args) async {
  await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
    _channel.name,
    const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
    (_) {},
  );
}

String finalResult(String words) => jsonEncode({
      'alternates': [
        {'recognizedWords': words, 'confidence': 0.9}
      ],
      'resultType': 2,
    });

Future<ProviderContainer> listeningQuiz(WidgetTester tester) async {
  fakeRecognizer();
  final c = await makeContainer();
  c.read(voiceQuizProvider);
  await tester.pump();
  await tester.pump();
  expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.idle);
  await c.read(voiceQuizProvider.notifier).startListening();
  expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.listening);
  return c;
}

void main() {
  testWidgets(
      'Android: "done" before the word shows Checking, not an error, '
      'then the word is marked', (tester) async {
    final c = await listeningQuiz(tester);
    final word = NatoData.lookup[c.read(voiceQuizProvider).currentLetter]!;

    await fromNative('notifyStatus', 'notListening');
    await fromNative('notifyStatus', 'done');
    await fromNative('notifyError',
        jsonEncode({'errorMsg': 'error_no_match', 'permanent': true}));
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.processing);

    await tester.pump(const Duration(seconds: 2));
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.processing);

    await fromNative('textRecognition', finalResult(word));
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.correct);

    // The give-up timer doesn't undo the answer later.
    await tester.pump(voiceResultGrace);
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.correct);
  });

  testWidgets('silence: no word after the mic stops ends as no speech',
      (tester) async {
    final c = await listeningQuiz(tester);
    await fromNative('notifyStatus', 'notListening');
    await fromNative('notifyStatus', 'doneNoResult');
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.processing);
    await tester.pump(voiceResultGrace);
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.noSpeech);

    // A word arriving after giving up is ignored.
    await fromNative('textRecognition', finalResult('Alfa'));
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.noSpeech);
  });

  testWidgets(
      'after a wrong word the learner can say it again; the first '
      'answer is the one scored', (tester) async {
    final c = await listeningQuiz(tester);
    final letter = c.read(voiceQuizProvider).currentLetter!;
    await fromNative('textRecognition', finalResult('banana'));
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.incorrect);

    await c.read(voiceQuizProvider.notifier).startListening();
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.listening);
    await fromNative('textRecognition', finalResult(NatoData.lookup[letter]!));
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.correct);
    expect(c.read(voiceQuizProvider).results, {letter: false});
    await tester.pump(const Duration(seconds: 7)); // the plugin's own timers
  });

  testWidgets('no offline language pack on Android offers online listening',
      (tester) async {
    final c = await listeningQuiz(tester);
    await fromNative(
        'notifyError',
        jsonEncode(
            {'errorMsg': 'error_language_unavailable', 'permanent': true}));
    expect(
        c.read(voiceQuizProvider).status, VoiceQuizStatus.offlineUnavailable);
    await tester.pump(const Duration(seconds: 7));
  });
}
