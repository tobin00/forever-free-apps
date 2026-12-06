import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

enum BeepSound { bright, warm, chime }

extension BeepSoundInfo on BeepSound {
  String get label => switch (this) {
        BeepSound.bright => 'Bright',
        BeepSound.warm => 'Warm',
        BeepSound.chime => 'Chime',
      };
  double get frequency => switch (this) {
        BeepSound.bright => 740,
        BeepSound.warm => 510,
        BeepSound.chime => 880,
      };
}

/// Short beep length; the final beep is 50% longer and 180 Hz higher.
const shortBeepSeconds = 0.12;
const finalBeepSeconds = 0.18;

/// A mono 16-bit WAV of a sine beep with a quick attack and exponential decay.
Uint8List sineWav({required double frequency, required double seconds, int sampleRate = 44100}) {
  final samples = (seconds * sampleRate).round();
  final data = ByteData(44 + samples * 2);
  void ascii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  data.setUint32(4, 36 + samples * 2, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little); // PCM
  data.setUint16(22, 1, Endian.little); // mono
  data.setUint32(24, sampleRate, Endian.little);
  data.setUint32(28, sampleRate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  data.setUint32(40, samples * 2, Endian.little);

  final attack = (0.01 * sampleRate).round();
  for (var i = 0; i < samples; i++) {
    final t = i / sampleRate;
    final env = i < attack ? i / attack : math.pow(0.0005, (i - attack) / (samples - attack)).toDouble();
    final v = math.sin(2 * math.pi * frequency * t) * env * 0.9;
    data.setInt16(44 + i * 2, (v * 32767).round(), Endian.little);
  }
  return data.buffer.asUint8List();
}

/// Plays the 3-2-1 countdown beeps. Sounds are generated in memory, so the
/// app needs no audio files and no network.
class Beeper {
  final AudioPlayer _short = AudioPlayer();
  final AudioPlayer _final = AudioPlayer();
  BeepSound? _loaded;
  double _volume = 0.7;

  static bool _contextSet = false;

  Future<void> prepare(BeepSound sound, double volume) async {
    if (!_contextSet) {
      _contextSet = true;
      // Play even with the silent switch on, and duck (not stop) music.
      await AudioPlayer.global.setAudioContext(AudioContextConfig(
        respectSilence: false,
        focus: AudioContextConfigFocus.duckOthers,
        stayAwake: false,
      ).build());
    }
    _volume = volume;
    if (_loaded != sound) {
      _loaded = sound;
      for (final p in [_short, _final]) {
        await p.setReleaseMode(ReleaseMode.stop);
      }
      await _short.setSource(BytesSource(
        sineWav(frequency: sound.frequency, seconds: shortBeepSeconds),
        mimeType: 'audio/wav',
      ));
      await _final.setSource(BytesSource(
        sineWav(frequency: sound.frequency + 180, seconds: finalBeepSeconds),
        mimeType: 'audio/wav',
      ));
    }
    await _short.setVolume(volume);
    await _final.setVolume(volume);
  }

  Future<void> beep({required bool isFinal}) async {
    if (_volume <= 0) return;
    final p = isFinal ? _final : _short;
    await p.seek(Duration.zero);
    await p.resume();
  }

  Future<void> dispose() async {
    await _short.dispose();
    await _final.dispose();
  }
}
