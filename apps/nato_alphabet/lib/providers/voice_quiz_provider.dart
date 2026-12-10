import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../data/nato_alphabet.dart';
import 'progress_provider.dart';
import 'voice_quiz_settings_provider.dart';

enum VoiceQuizStatus {
  /// STT not yet initialized (first load after enabling).
  initializing,

  /// Ready — waiting for user to tap the mic button.
  idle,

  /// Mic is active, listening for speech.
  listening,

  /// Recognized word matched the expected NATO word.
  correct,

  /// Recognized word did not match.
  incorrect,

  /// Listening ended with no recognizable speech.
  noSpeech,

  /// Microphone permission was denied.
  permissionDenied,

  /// The phone can't recognize speech offline, and the learner hasn't chosen
  /// the online speech service.
  offlineUnavailable,
}

class VoiceQuizState {
  final List<String> shuffledLetters;
  final int currentIndex;
  final VoiceQuizStatus status;

  /// The word(s) the recognizer heard — shown on incorrect / correct feedback.
  final String? heardWord;

  /// The first answer for each letter this round: true when said right.
  final Map<String, bool> results;

  /// Letters that became known in this round.
  final List<String> newlyKnown;

  /// This round's number for the progress record; 0 until the first answer.
  final int round;

  const VoiceQuizState({
    required this.shuffledLetters,
    required this.currentIndex,
    required this.status,
    this.heardWord,
    this.results = const {},
    this.newlyKnown = const [],
    this.round = 0,
  });

  int get rightCount => results.values.where((r) => r).length;

  /// Letters said wrong, in the order they came up.
  List<String> get misses => [
        for (final l in shuffledLetters)
          if (results[l] == false) l
      ];

  bool get isComplete => currentIndex >= shuffledLetters.length;
  String? get currentLetter =>
      isComplete ? null : shuffledLetters[currentIndex];
  String? get currentNatoWord =>
      currentLetter == null ? null : NatoData.lookup[currentLetter];

  /// 1-based progress counter.
  int get progress => min(currentIndex + 1, shuffledLetters.length);
  int get total => shuffledLetters.length;

  VoiceQuizState copyWith({
    List<String>? shuffledLetters,
    int? currentIndex,
    VoiceQuizStatus? status,
    String? heardWord,
    bool clearHeardWord = false,
    Map<String, bool>? results,
    List<String>? newlyKnown,
    int? round,
  }) {
    return VoiceQuizState(
      shuffledLetters: shuffledLetters ?? this.shuffledLetters,
      currentIndex: currentIndex ?? this.currentIndex,
      status: status ?? this.status,
      heardWord: clearHeardWord ? null : (heardWord ?? this.heardWord),
      results: results ?? this.results,
      newlyKnown: newlyKnown ?? this.newlyKnown,
      round: round ?? this.round,
    );
  }

  static VoiceQuizState initial() {
    final letters = NatoData.entries.map((e) => e.letter).toList()
      ..shuffle(Random());
    return VoiceQuizState(
      shuffledLetters: letters,
      currentIndex: 0,
      status: VoiceQuizStatus.initializing,
    );
  }
}

// ---------------------------------------------------------------------------
// Recognized-word aliases.
// Speech engines often return common English spellings instead of the official
// NATO spellings (e.g. "alpha" for "alfa", "juliet" for "juliett").
// ---------------------------------------------------------------------------
const _aliases = <String, List<String>>{
  'A': ['alfa', 'alpha'],
  'C': ['charlie', 'charley'],
  'J': ['juliett', 'juliet'],
  'M': ['mike', 'mic'],
  'W': ['whiskey', 'whisky'],
  'X': ['x-ray', 'x ray', 'xray', 'ex-ray', 'ex ray'],
};

/// Whether the recognizer's text [heard] says the code word for [letter].
/// Engines add punctuation and capitals ("Alpha."), and people sometimes say
/// more than the word ("it's Bravo"), so this compares words, not the whole
/// phrase.
bool isVoiceMatch(String letter, String heard) {
  final expected = NatoData.lookup[letter]?.toLowerCase();
  if (expected == null) return false;
  final targets = {expected, ...?_aliases[letter]};
  final cleaned =
      heard.toLowerCase().replaceAll(RegExp(r"[^a-z\-' ]"), ' ').trim();
  final words =
      cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (targets.contains(words.join(' '))) return true;
  for (var i = 0; i < words.length; i++) {
    if (targets.contains(words[i])) return true;
    if (i + 1 < words.length) {
      final pair = '${words[i]} ${words[i + 1]}';
      if (targets.contains(pair)) return true;
    }
  }
  return false;
}

/// Whether a failed `listen` means the phone can't recognize speech offline.
@visibleForTesting
bool isOfflineUnsupported(Object error) {
  final message = switch (error) {
    ListenFailedException(:final message) => message,
    PlatformException(:final code, :final message) =>
      code == 'onDeviceError' ? 'on device' : message,
    _ => null,
  };
  return (message ?? '').toLowerCase().contains('on device');
}

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

class VoiceQuizNotifier extends Notifier<VoiceQuizState> {
  final _speech = SpeechToText();

  @override
  VoiceQuizState build() {
    ref.onDispose(() {
      _speech.cancel();
    });
    // Kick off async init without blocking build().
    Future.microtask(_init);
    return VoiceQuizState.initial();
  }

  // -------------------------------------------------------------------------
  // Initialization
  // -------------------------------------------------------------------------

  Future<void> _init() async {
    if (!ref.mounted) return;
    try {
      final available = await _speech.initialize(
        onError: _onError,
        onStatus: _onStatus,
      );
      // The quiz may have been closed while the recognizer started.
      if (!ref.mounted) return;
      if (!available) {
        state = state.copyWith(status: VoiceQuizStatus.permissionDenied);
      } else {
        state = state.copyWith(status: VoiceQuizStatus.idle);
      }
    } catch (_) {
      // Platform channel not available (e.g. in unit tests).
      if (!ref.mounted) return;
      state = state.copyWith(status: VoiceQuizStatus.permissionDenied);
    }
  }

  // -------------------------------------------------------------------------
  // Public API
  // -------------------------------------------------------------------------

  Future<void> startListening() async {
    if (state.status == VoiceQuizStatus.listening) return;
    if (state.isComplete) return;

    state =
        state.copyWith(status: VoiceQuizStatus.listening, clearHeardWord: true);

    // Offline recognition keeps the spoken word on the phone. Android falls
    // back to its usual recognizer by itself; iOS refuses instead, so the
    // learner is asked before the online service is used.
    final online = ref.read(voiceOnlineAllowedProvider);
    try {
      await _speech.listen(
        onResult: _onResult,
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 6),
          pauseFor: const Duration(seconds: 2),
          partialResults: false,
          cancelOnError: true,
          onDevice: !online,
        ),
      );
    } on Object catch (e) {
      // The plugin turns iOS's "on device recognition is not supported"
      // into a ListenFailedException, keeping only the message.
      if (!ref.mounted) return;
      await _speech.cancel();
      if (!ref.mounted) return;
      state = state.copyWith(
        status: !online && isOfflineUnsupported(e)
            ? VoiceQuizStatus.offlineUnavailable
            : VoiceQuizStatus.noSpeech,
        clearHeardWord: true,
      );
    }
  }

  /// The learner chose the online speech service: remember it and listen.
  Future<void> useOnlineRecognition() async {
    ref.read(voiceOnlineAllowedProvider.notifier).setAllowed(true);
    state = state.copyWith(status: VoiceQuizStatus.idle);
    await startListening();
  }

  Future<void> cancelListening() async {
    await _speech.cancel();
    if (!ref.mounted) return;
    if (state.status == VoiceQuizStatus.listening) {
      state =
          state.copyWith(status: VoiceQuizStatus.idle, clearHeardWord: true);
    }
  }

  void next() {
    if (state.isComplete) return;
    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      status: VoiceQuizStatus.idle,
      clearHeardWord: true,
    );
  }

  void restart() {
    if (state.status == VoiceQuizStatus.listening) _speech.cancel();
    final letters = NatoData.entries.map((e) => e.letter).toList()
      ..shuffle(Random());
    // Keep a blocked microphone, missing offline recognition or a recognizer
    // still starting up as it is:
    // restarting the round doesn't change either.
    final keep = state.status == VoiceQuizStatus.permissionDenied ||
        state.status == VoiceQuizStatus.offlineUnavailable ||
        state.status == VoiceQuizStatus.initializing;
    state = VoiceQuizState(
      shuffledLetters: letters,
      currentIndex: 0,
      status: keep ? state.status : VoiceQuizStatus.idle,
      heardWord: null,
    );
  }

  // -------------------------------------------------------------------------
  // STT callbacks
  // -------------------------------------------------------------------------

  void _onResult(SpeechRecognitionResult result) {
    if (!ref.mounted) return; // a late callback after the quiz closed
    if (!result.finalResult) return;

    final heard = result.recognizedWords.trim();

    if (heard.isEmpty) {
      state = state.copyWith(
          status: VoiceQuizStatus.noSpeech, clearHeardWord: true);
      return;
    }

    final letter = state.currentLetter;
    if (letter == null) return;

    final correct = isVoiceMatch(letter, heard);
    _recordAnswer(letter, correct);
    state = state.copyWith(
      status: correct ? VoiceQuizStatus.correct : VoiceQuizStatus.incorrect,
      heardWord: heard,
    );
  }

  /// Counts the first answer for each letter in this round towards the
  /// score, the streak and known letters.
  void _recordAnswer(String letter, bool correct) {
    if (state.results.containsKey(letter)) return;
    final progress = ref.read(progressProvider.notifier);
    final round = state.round == 0 ? progress.newRound() : state.round;
    final newlyKnown = progress.record(letter, correct: correct, round: round);
    state = state.copyWith(
      round: round,
      results: {...state.results, letter: correct},
      newlyKnown: newlyKnown ? [...state.newlyKnown, letter] : null,
    );
  }

  void _onStatus(String status) {
    if (!ref.mounted) return; // a late callback after the quiz closed
    // When the engine finishes without calling onResult (e.g. silence timeout),
    // treat it as no speech detected.
    if (status == 'done' && state.status == VoiceQuizStatus.listening) {
      state = state.copyWith(
          status: VoiceQuizStatus.noSpeech, clearHeardWord: true);
    }
  }

  void _onError(dynamic error) {
    if (!ref.mounted) return; // a late callback after the quiz closed
    if (state.status == VoiceQuizStatus.listening) {
      state = state.copyWith(
          status: VoiceQuizStatus.noSpeech, clearHeardWord: true);
    }
  }
}

final voiceQuizProvider =
    NotifierProvider<VoiceQuizNotifier, VoiceQuizState>(VoiceQuizNotifier.new);
