import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/countries.dart';

/// Right answers in a row, each in a different quiz session, that master a
/// flag and earn its passport stamp.
const masteryStreak = 3;

/// How one flag is going.
class FlagProgress {
  /// Right answers in a row, counting at most one per quiz session.
  final int streak;

  /// The session that last counted towards [streak].
  final int lastSession;

  /// When the flag was mastered (milliseconds since epoch); null if not yet.
  /// A stamp, once earned, stays even after a later miss.
  final int? masteredAt;

  const FlagProgress({this.streak = 0, this.lastSession = 0, this.masteredAt});

  bool get isMastered => masteredAt != null;

  Map<String, dynamic> toJson() =>
      {'s': streak, 'l': lastSession, if (masteredAt != null) 'm': masteredAt};

  factory FlagProgress.fromJson(Map<String, dynamic> j) => FlagProgress(
        streak: (j['s'] as num?)?.toInt() ?? 0,
        lastSession: (j['l'] as num?)?.toInt() ?? 0,
        masteredAt: (j['m'] as num?)?.toInt(),
      );
}

/// Everything the passport, streak and daily set remember between visits.
class ProgressState {
  final Map<String, FlagProgress> flags;

  /// Days in a row with at least one answer, ending on [lastPlayedDay].
  final int dayStreak;
  final int bestDayStreak;
  final String? lastPlayedDay;

  /// The last day the daily set was finished, and its score.
  final String? dailyDoneDay;
  final int dailyRight;
  final int dailyTotal;

  const ProgressState({
    this.flags = const {},
    this.dayStreak = 0,
    this.bestDayStreak = 0,
    this.lastPlayedDay,
    this.dailyDoneDay,
    this.dailyRight = 0,
    this.dailyTotal = 0,
  });

  bool isMastered(String iso) => flags[iso]?.isMastered ?? false;

  int get masteredCount => flags.values.where((f) => f.isMastered).length;

  int masteredIn(String region) => CountriesData.byRegion(region)
      .where((c) => isMastered(c.isoCode))
      .length;

  /// The day streak as of [today]: it lapses after a whole day without play.
  int currentDayStreak(DateTime today) {
    if (lastPlayedDay == null) return 0;
    final t = dayKey(today);
    final y = dayKey(today.subtract(const Duration(days: 1)));
    return lastPlayedDay == t || lastPlayedDay == y ? dayStreak : 0;
  }

  bool dailyDoneOn(DateTime today) => dailyDoneDay == dayKey(today);

  /// Flags mastered in the last [days] days, newest first.
  List<String> recentStamps(DateTime now, {int days = 7}) {
    final since = now.subtract(Duration(days: days)).millisecondsSinceEpoch;
    final recent = flags.entries
        .where((e) => (e.value.masteredAt ?? 0) >= since)
        .toList()
      ..sort((a, b) => b.value.masteredAt!.compareTo(a.value.masteredAt!));
    return [for (final e in recent) e.key];
  }

  ProgressState copyWith({
    Map<String, FlagProgress>? flags,
    int? dayStreak,
    int? bestDayStreak,
    String? lastPlayedDay,
    String? dailyDoneDay,
    int? dailyRight,
    int? dailyTotal,
  }) =>
      ProgressState(
        flags: flags ?? this.flags,
        dayStreak: dayStreak ?? this.dayStreak,
        bestDayStreak: bestDayStreak ?? this.bestDayStreak,
        lastPlayedDay: lastPlayedDay ?? this.lastPlayedDay,
        dailyDoneDay: dailyDoneDay ?? this.dailyDoneDay,
        dailyRight: dailyRight ?? this.dailyRight,
        dailyTotal: dailyTotal ?? this.dailyTotal,
      );

  Map<String, dynamic> toJson() => {
        'flags': {for (final e in flags.entries) e.key: e.value.toJson()},
        'dayStreak': dayStreak,
        'bestDayStreak': bestDayStreak,
        'lastPlayedDay': lastPlayedDay,
        'dailyDoneDay': dailyDoneDay,
        'dailyRight': dailyRight,
        'dailyTotal': dailyTotal,
      };

  factory ProgressState.fromJson(Map<String, dynamic> j) => ProgressState(
        flags: {
          for (final e in ((j['flags'] as Map?) ?? {}).entries)
            e.key as String:
                FlagProgress.fromJson(Map<String, dynamic>.from(e.value as Map)),
        },
        dayStreak: (j['dayStreak'] as num?)?.toInt() ?? 0,
        bestDayStreak: (j['bestDayStreak'] as num?)?.toInt() ?? 0,
        lastPlayedDay: j['lastPlayedDay'] as String?,
        dailyDoneDay: j['dailyDoneDay'] as String?,
        dailyRight: (j['dailyRight'] as num?)?.toInt() ?? 0,
        dailyTotal: (j['dailyTotal'] as num?)?.toInt() ?? 0,
      );
}

/// A calendar day in local time, as "2026-12-05".
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The clock the app reads; tests replace it.
DateTime Function() clock = DateTime.now;

class ProgressNotifier extends Notifier<ProgressState> {
  static const _key = 'progress_v1';
  late Future<void> _loaded;

  @override
  ProgressState build() {
    _loaded = _load();
    return const ProgressState();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      state = ProgressState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // A corrupt record starts the passport afresh rather than crashing.
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(state.toJson()));
  }

  /// Records a quiz answer for [iso] in quiz session [session]. Returns true
  /// when this answer masters the flag.
  Future<bool> record(String iso, {required bool correct, required int session}) async {
    await _loaded;
    final now = clock();
    final old = state.flags[iso] ?? const FlagProgress();
    FlagProgress next;
    var newlyMastered = false;
    if (!correct) {
      next = FlagProgress(lastSession: old.lastSession, masteredAt: old.masteredAt);
    } else if (old.lastSession == session) {
      next = old; // already counted in this session
    } else {
      final streak = old.streak + 1;
      final mastered = old.masteredAt ??
          (streak >= masteryStreak ? now.millisecondsSinceEpoch : null);
      newlyMastered = !old.isMastered && mastered != null;
      next = FlagProgress(streak: streak, lastSession: session, masteredAt: mastered);
    }
    state = _played(state.copyWith(flags: {...state.flags, iso: next}), now);
    await _save();
    return newlyMastered;
  }

  /// Records that today's daily set was finished.
  Future<void> completeDaily({required int right, required int total}) async {
    await _loaded;
    state = state.copyWith(
      dailyDoneDay: dayKey(clock()),
      dailyRight: right,
      dailyTotal: total,
    );
    await _save();
  }

  /// Wipes the passport, streaks and daily record (Settings).
  Future<void> reset() async {
    await _loaded;
    state = const ProgressState();
    await _save();
  }

  ProgressState _played(ProgressState s, DateTime now) {
    final today = dayKey(now);
    if (s.lastPlayedDay == today) return s;
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    final streak = s.lastPlayedDay == yesterday ? s.dayStreak + 1 : 1;
    return s.copyWith(
      lastPlayedDay: today,
      dayStreak: streak,
      bestDayStreak: streak > s.bestDayStreak ? streak : s.bestDayStreak,
    );
  }
}

final progressProvider = NotifierProvider<ProgressNotifier, ProgressState>(
  ProgressNotifier.new,
);
