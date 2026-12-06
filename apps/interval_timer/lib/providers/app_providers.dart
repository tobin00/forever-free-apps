import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio/beeper.dart';
import '../models/workout.dart';
import '../theme/timer_theme.dart';

class TimerSettings {
  final BeepSound sound;
  final double volume;
  final DialStyle style;
  final ThemeMode themeMode;
  /// Silences the beeps; the dial still ticks.
  final bool muted;
  /// Keeps the screen on while a workout runs.
  final bool keepAwake;

  const TimerSettings({
    this.sound = BeepSound.bright,
    this.volume = 0.7,
    this.style = DialStyle.ring,
    this.themeMode = ThemeMode.system,
    this.muted = false,
    this.keepAwake = true,
  });

  /// The volume the beeps actually play at.
  double get effectiveVolume => muted ? 0 : volume;

  TimerSettings copyWith({
    BeepSound? sound,
    double? volume,
    DialStyle? style,
    ThemeMode? themeMode,
    bool? muted,
    bool? keepAwake,
  }) =>
      TimerSettings(
        sound: sound ?? this.sound,
        volume: volume ?? this.volume,
        style: style ?? this.style,
        themeMode: themeMode ?? this.themeMode,
        muted: muted ?? this.muted,
        keepAwake: keepAwake ?? this.keepAwake,
      );
}

T _byName<T extends Enum>(List<T> values, String? name, T fallback) =>
    values.firstWhere((v) => v.name == name, orElse: () => fallback);

class SettingsNotifier extends Notifier<TimerSettings> {
  @override
  TimerSettings build() {
    _load();
    return const TimerSettings();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = TimerSettings(
      sound: _byName(BeepSound.values, p.getString('sound'), BeepSound.bright),
      volume: p.getDouble('volume') ?? 0.7,
      // Older versions stored pulse/minimal/neon; those fall back to Ring.
      style: _byName(DialStyle.values, p.getString('style'), DialStyle.ring),
      themeMode: _byName(ThemeMode.values, p.getString('themeMode'), ThemeMode.system),
      muted: p.getBool('muted') ?? false,
      keepAwake: p.getBool('keepAwake') ?? true,
    );
  }

  Future<void> update(TimerSettings s) async {
    state = s;
    final p = await SharedPreferences.getInstance();
    await p.setString('sound', s.sound.name);
    await p.setDouble('volume', s.volume);
    await p.setString('style', s.style.name);
    await p.setString('themeMode', s.themeMode.name);
    await p.setBool('muted', s.muted);
    await p.setBool('keepAwake', s.keepAwake);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, TimerSettings>(SettingsNotifier.new);

/// Saved workouts, newest first, kept only on this device.
class WorkoutsNotifier extends Notifier<List<Workout>> {
  static const _key = 'workouts';
  static const maxSaved = 40;

  @override
  List<Workout> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) return;
    try {
      state = (jsonDecode(raw) as List)
          .map((e) => Workout.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Unreadable data: start fresh rather than crash.
    }
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(state.map((w) => w.toJson()).toList()));
  }

  /// Saves [w], replacing any workout with the same name.
  Future<Workout> save(Workout w) async {
    final saved = Workout(
      id: w.id.isEmpty ? _newId() : w.id,
      name: w.name,
      work: w.work,
      rest: w.rest,
      rounds: w.rounds,
      totalSeconds: w.totalSeconds,
    );
    state = [saved, ...state.where((x) => x.name != saved.name && x.id != saved.id)]
        .take(maxSaved)
        .toList();
    await _persist();
    return saved;
  }

  /// Puts back a workout removed by [delete] at its old position (Undo).
  Future<void> restore(Workout w, int index) async {
    if (state.any((x) => x.id == w.id)) return;
    final list = [...state];
    list.insert(index.clamp(0, list.length), w);
    state = list;
    await _persist();
  }

  Future<void> delete(String id) async {
    state = state.where((w) => w.id != id).toList();
    await _persist();
  }

  static String _newId() {
    final r = Random();
    return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${r.nextInt(1 << 30).toRadixString(36)}';
  }
}

final workoutsProvider = NotifierProvider<WorkoutsNotifier, List<Workout>>(WorkoutsNotifier.new);
