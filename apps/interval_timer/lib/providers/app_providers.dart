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

  const TimerSettings({
    this.sound = BeepSound.bright,
    this.volume = 0.7,
    this.style = DialStyle.pulse,
    this.themeMode = ThemeMode.system,
  });

  TimerSettings copyWith({BeepSound? sound, double? volume, DialStyle? style, ThemeMode? themeMode}) =>
      TimerSettings(
        sound: sound ?? this.sound,
        volume: volume ?? this.volume,
        style: style ?? this.style,
        themeMode: themeMode ?? this.themeMode,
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
      style: _byName(DialStyle.values, p.getString('style'), DialStyle.pulse),
      themeMode: _byName(ThemeMode.values, p.getString('themeMode'), ThemeMode.system),
    );
  }

  Future<void> update(TimerSettings s) async {
    state = s;
    final p = await SharedPreferences.getInstance();
    await p.setString('sound', s.sound.name);
    await p.setDouble('volume', s.volume);
    await p.setString('style', s.style.name);
    await p.setString('themeMode', s.themeMode.name);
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
