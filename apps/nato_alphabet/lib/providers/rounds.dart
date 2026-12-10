import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'letter_quiz_provider.dart';
import 'voice_quiz_provider.dart';

/// Before opening [route]: a round that was finished (its results already
/// shown) starts over, rather than reopening on its last page.
void freshRoundIfDone(WidgetRef ref, String route) {
  if (route == '/letter-quiz' && ref.read(letterQuizProvider).isComplete) {
    ref.read(letterQuizProvider.notifier).restart();
  }
  // Reading the voice quiz would start the microphone, so only if it exists.
  if (route == '/voice-quiz' &&
      ref.read(voiceQuizProvider.exists) &&
      ref.read(voiceQuizProvider).isComplete) {
    ref.read(voiceQuizProvider.notifier).restart();
  }
}
