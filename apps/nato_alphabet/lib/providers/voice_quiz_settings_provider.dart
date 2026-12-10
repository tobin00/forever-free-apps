import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme_mode_provider.dart';

const _kVoiceQuizEnabledKey = 'voice_quiz_enabled';

class VoiceQuizSettingsNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kVoiceQuizEnabledKey) ?? false;
  }

  void setEnabled(bool enabled) {
    state = enabled;
    ref.read(sharedPreferencesProvider).setBool(_kVoiceQuizEnabledKey, enabled);
  }
}

final voiceQuizEnabledProvider =
    NotifierProvider<VoiceQuizSettingsNotifier, bool>(
        VoiceQuizSettingsNotifier.new);

const _kVoiceOnlineKey = 'voice_online_allowed';

/// Whether the voice quiz may use the phone's online speech service (Apple's
/// or Google's) on phones that can't recognize speech offline. Off until the
/// learner chooses it, because the spoken word then leaves the phone.
class VoiceOnlineNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(_kVoiceOnlineKey) ?? false;

  void setAllowed(bool allowed) {
    state = allowed;
    ref.read(sharedPreferencesProvider).setBool(_kVoiceOnlineKey, allowed);
  }
}

final voiceOnlineAllowedProvider =
    NotifierProvider<VoiceOnlineNotifier, bool>(VoiceOnlineNotifier.new);
