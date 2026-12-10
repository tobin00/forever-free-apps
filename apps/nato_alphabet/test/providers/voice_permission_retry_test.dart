import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nato_alphabet/providers/voice_quiz_provider.dart';

import '../support/container.dart';

const _channel = MethodChannel('plugin.csdcorp.com/speech_to_text');

// Its own file: the speech plugin is one object per test run, and it
// remembers a recognizer that once started.
void main() {
  testWidgets('a microphone allowed later is picked up on retry',
      (tester) async {
    var allowed = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            _channel,
            (call) async => switch (call.method) {
                  'initialize' || 'has_permission' => allowed,
                  _ => true,
                });
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null));
    final c = await makeContainer();
    c.read(voiceQuizProvider);
    await tester.pump();
    await tester.pump();
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.permissionDenied);

    // Back in the app with the microphone still off: no new prompt.
    await c.read(voiceQuizProvider.notifier).recheckPermission();
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.permissionDenied);

    // Allowed in Settings meanwhile: the quiz starts up on return.
    allowed = true;
    await c.read(voiceQuizProvider.notifier).recheckPermission();
    expect(c.read(voiceQuizProvider).status, VoiceQuizStatus.idle);
  });
}
