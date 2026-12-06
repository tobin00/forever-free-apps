import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:nato_alphabet/providers/voice_quiz_provider.dart';
import 'package:nato_alphabet/providers/voice_quiz_settings_provider.dart';

import '../support/container.dart';

const _channel = MethodChannel('plugin.csdcorp.com/speech_to_text');

/// Fakes an iPhone that can't recognise speech offline: `listen` with
/// onDevice fails the way the plugin reports it, and works without.
List<Map<Object?, Object?>> fakeIphoneWithoutOfflineSpeech() {
  final listens = <Map<Object?, Object?>>[];
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (call) async {
    switch (call.method) {
      case 'listen':
        final args = Map<Object?, Object?>.from(call.arguments as Map);
        listens.add(args);
        if (args['onDevice'] == true) {
          throw PlatformException(
              code: 'onDeviceError',
              message: 'on device recognition is not supported on this device');
        }
        return true;
      default:
        return true;
    }
  });
  addTearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, null));
  return listens;
}

Future<void> flush() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a phone without offline speech asks before going online', () async {
    final listens = fakeIphoneWithoutOfflineSpeech();
    final c = await makeContainer();
    c.read(voiceQuizProvider);
    await flush();
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.idle);

    await c.read(voiceQuizProvider.notifier).startListening();
    expect(listens.single['onDevice'], isTrue);
    expect(
        c.read(voiceQuizProvider).status, VoiceQuizStatus.offlineUnavailable);

    // Restarting the round doesn't hide the question.
    c.read(voiceQuizProvider.notifier).restart();
    expect(
        c.read(voiceQuizProvider).status, VoiceQuizStatus.offlineUnavailable);

    await c.read(voiceQuizProvider.notifier).useOnlineRecognition();
    expect(listens.last['onDevice'], isFalse);
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.listening);
    expect(c.read(voiceOnlineAllowedProvider), isTrue);
  });

  test('once allowed, listening goes straight to the online service', () async {
    final listens = fakeIphoneWithoutOfflineSpeech();
    final c = await makeContainer({'voice_online_allowed': true});
    c.read(voiceQuizProvider);
    await flush();
    await c.read(voiceQuizProvider.notifier).startListening();
    expect(listens.single['onDevice'], isFalse);
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.listening);
  });

  test('recognises the plugin errors that mean no offline speech', () {
    expect(
        isOfflineUnsupported(ListenFailedException(
            'on device recognition is not supported on this device')),
        isTrue);
    expect(
        isOfflineUnsupported(PlatformException(code: 'onDeviceError')), isTrue);
    expect(isOfflineUnsupported(ListenFailedException('busy')), isFalse);
    expect(isOfflineUnsupported(StateError('x')), isFalse);
  });
}
