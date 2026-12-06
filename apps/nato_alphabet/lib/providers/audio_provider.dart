import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks which NATO word is currently playing (null = nothing playing).
/// Manages a single shared AudioPlayer so only one clip plays at a time, and
/// can play a list of clips one after another (a word's spelling).
class AudioNotifier extends Notifier<String?> {
  AudioPlayer? _player;
  StreamSubscription<void>? _completeSub;
  final List<String> _queue = [];

  AudioPlayer get _p {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _completeSub = player.onPlayerComplete.listen((_) => _playNextInQueue());
    _player = player;
    return player;
  }

  @override
  String? build() {
    ref.onDispose(() {
      _completeSub?.cancel();
      _player?.dispose();
    });
    return null;
  }

  /// Play the audio for [word], or stop it if it's already playing.
  Future<void> toggle(String word) async {
    if (state == word && _queue.isEmpty) {
      await stop();
    } else {
      _queue.clear();
      await _play(word);
    }
  }

  /// Plays each of [words] in turn: a word's spelling in code.
  Future<void> playAll(List<String> words) async {
    if (words.isEmpty) return;
    _queue
      ..clear()
      ..addAll(words.skip(1));
    await _play(words.first);
  }

  Future<void> stop() async {
    _queue.clear();
    state = null;
    try {
      await _player?.stop();
    } catch (_) {
      // Nothing was playing.
    }
  }

  Future<void> _play(String word) async {
    state = word;
    try {
      await _p.stop();
      // AssetSource path is relative to the assets/ directory in pubspec.
      await _p.play(AssetSource('audio/${word.toLowerCase()}.wav'));
    } catch (_) {
      // No audio output (or no plugin in tests): don't leave a stuck "playing"
      // state behind.
      _queue.clear();
      if (ref.mounted) state = null;
    }
  }

  void _playNextInQueue() {
    if (!ref.mounted) return;
    if (_queue.isEmpty) {
      state = null;
      return;
    }
    _play(_queue.removeAt(0));
  }
}

final audioProvider =
    NotifierProvider<AudioNotifier, String?>(AudioNotifier.new);
