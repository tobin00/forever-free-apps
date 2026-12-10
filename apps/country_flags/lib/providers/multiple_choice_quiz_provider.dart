import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/countries.dart';
import '../data/tricky_flag_groups.dart';
import '../models/country.dart';
import '../models/custom_quiz_config.dart';
import '../models/mc_quiz_state.dart';
import '../models/quiz_question.dart';
import 'mistakes_provider.dart';
import 'progress_provider.dart';
import 'saved_quiz.dart';

// ── Custom quiz config ────────────────────────────────────────────────────────

class CustomQuizConfigNotifier extends Notifier<CustomQuizConfig> {
  @override
  CustomQuizConfig build() => const CustomQuizConfig();

  void update(CustomQuizConfig config) => state = config;
}

final customQuizConfigProvider =
    NotifierProvider<CustomQuizConfigNotifier, CustomQuizConfig>(
  CustomQuizConfigNotifier.new,
);

// ── Shared base notifier ──────────────────────────────────────────────────────

abstract class MCQuizNotifier extends Notifier<MCQuizState> {
  final _rng = Random();

  List<QuizQuestion> buildQuestions();
  bool get loopForever => false;

  /// Where an unfinished round is saved for resuming; null = not saved.
  String? get saveKey => null;

  /// Anything else the round needs saved alongside the questions.
  Map<String, dynamic> extraSaveData() => const {};

  /// Picks up a saved round where it was left.
  void restore(MCQuizState saved) => state = saved;

  /// Forgets the saved round, for a fresh start.
  Future<void> clearSaved() async {
    final key = saveKey;
    if (key != null) await SavedQuizStore.clear(key);
  }

  void _persist() {
    final key = saveKey;
    if (key == null) return;
    if (state.isComplete) {
      SavedQuizStore.clear(key);
    } else {
      SavedQuizStore.save(key, {...state.toJson(), ...extraSaveData()});
    }
  }

  @override
  MCQuizState build() => MCQuizState(questions: buildQuestions());

  /// Generates questions from [pool] with the given [direction].
  /// [distractorPool] defaults to all countries.
  List<QuizQuestion> _makeQuestions(
    List<Country> pool, {
    QuizDirection direction = QuizDirection.random,
    List<Country>? distractorPool,
  }) {
    final allCountries = distractorPool ?? CountriesData.all;
    return pool.map((correct) {
      final distractors = [...allCountries]
        ..remove(correct)
        ..shuffle(_rng);
      final options = [correct, ...distractors.take(3)]..shuffle(_rng);
      final isFlagToName = switch (direction) {
        QuizDirection.flagToName => true,
        QuizDirection.nameToFlag => false,
        QuizDirection.random => _rng.nextBool(),
      };
      return QuizQuestion(
        correct: correct,
        options: options,
        isFlagToName: isFlagToName,
      );
    }).toList();
  }

  /// Identifies this round for mastery: a flag counts once per session.
  final int session = DateTime.now().microsecondsSinceEpoch;

  void answer(String isoCode) {
    if (state.isAnswered) return;
    final correctIso = state.currentQuestion.correct.isoCode;
    final isRight = isoCode == correctIso;
    if (isRight) {
      ref.read(mistakesProvider.notifier).removeMistake(correctIso);
    } else {
      ref.read(mistakesProvider.notifier).addMistake(correctIso);
    }
    final points = isRight ? 100 * state.combo : 0;
    final streak = isRight ? state.streak + 1 : 0;
    state = state.copyWith(
      selectedIsoCode: isoCode,
      rightCount: isRight ? state.rightCount + 1 : state.rightCount,
      wrongCount: isRight ? state.wrongCount : state.wrongCount + 1,
      streak: streak,
      bestStreak: streak > state.bestStreak ? streak : state.bestStreak,
      score: state.score + points,
      lastPoints: points,
      misses: isRight ? null : [...state.misses, Miss(correctIso, isoCode)],
    );
    _persist();
    ref
        .read(progressProvider.notifier)
        .record(correctIso, correct: isRight, session: session)
        .then((mastered) {
      if (mastered && ref.mounted) {
        state = state.copyWith(newStamps: [...state.newStamps, correctIso]);
        _persist();
      }
    });
  }

  void next() {
    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.questions.length) {
      if (loopForever) {
        final reshuffled = [...state.questions]..shuffle(_rng);
        state = state.copyWith(
          questions: reshuffled,
          currentIndex: 0,
          clearSelected: true,
        );
      } else {
        state = state.copyWith(isComplete: true);
      }
    } else {
      state = state.copyWith(currentIndex: nextIndex, clearSelected: true);
    }
    _persist();
  }
}

// ── Multiple Choice Quiz ──────────────────────────────────────────────────────

class MultipleChoiceQuizNotifier extends MCQuizNotifier {
  @override
  String get saveKey => SavedQuizStore.multipleChoice;

  @override
  List<QuizQuestion> buildQuestions() {
    final pool = [...CountriesData.all]..shuffle(_rng);
    return _makeQuestions(pool);
  }
}

final multipleChoiceQuizProvider =
    NotifierProvider<MultipleChoiceQuizNotifier, MCQuizState>(
  MultipleChoiceQuizNotifier.new,
);

// ── Mistakes Quiz ─────────────────────────────────────────────────────────────

class MistakesQuizNotifier extends MCQuizNotifier {
  @override
  String get saveKey => SavedQuizStore.mistakes;

  @override
  List<QuizQuestion> buildQuestions() {
    final mistakeIsoCodes = ref.read(mistakesProvider);
    final pool = CountriesData.all
        .where((c) => mistakeIsoCodes.contains(c.isoCode))
        .toList()
      ..shuffle(_rng);
    return _makeQuestions(pool);
  }
}

final mistakesQuizProvider =
    NotifierProvider<MistakesQuizNotifier, MCQuizState>(
  MistakesQuizNotifier.new,
);

// ── Tricky Flags Quiz ─────────────────────────────────────────────────────────

class TrickyFlagsQuizNotifier extends MCQuizNotifier {
  @override
  String get saveKey => SavedQuizStore.trickyFlags;

  @override
  List<QuizQuestion> buildQuestions() {
    final questions = <QuizQuestion>[];

    for (final group in TrickyFlagGroupsData.all) {
      final groupCountries = CountriesData.all
          .where((c) => group.isoCodes.contains(c.isoCode))
          .toList();
      if (groupCountries.length < 2) continue;

      // Prefer group members as distractors; fill with random if < 4.
      final optionPool = [...groupCountries];
      if (optionPool.length < 4) {
        final fillers = [...CountriesData.all]
          ..removeWhere((c) => group.isoCodes.contains(c.isoCode))
          ..shuffle(_rng);
        optionPool.addAll(fillers.take(4 - optionPool.length));
      }

      for (final correct in [...groupCountries]..shuffle(_rng)) {
        final others = [...optionPool]
          ..remove(correct)
          ..shuffle(_rng);
        final options = [correct, ...others.take(3)]..shuffle(_rng);
        questions.add(QuizQuestion(
          correct: correct,
          options: options,
          isFlagToName: true, // Always flag → name for tricky flags
        ));
      }
    }

    return questions..shuffle(_rng);
  }
}

final trickyFlagsQuizProvider =
    NotifierProvider<TrickyFlagsQuizNotifier, MCQuizState>(
  TrickyFlagsQuizNotifier.new,
);

// ── Custom Quiz ───────────────────────────────────────────────────────────────

class CustomQuizNotifier extends MCQuizNotifier {
  @override
  bool get loopForever => ref.read(customQuizConfigProvider).loopForever;

  @override
  String get saveKey => SavedQuizStore.custom;

  @override
  Map<String, dynamic> extraSaveData() =>
      {'config': ref.read(customQuizConfigProvider).toJson()};

  @override
  List<QuizQuestion> buildQuestions() {
    final config = ref.read(customQuizConfigProvider);

    var pool = config.region != null
        ? CountriesData.byRegion(config.region!)
        : CountriesData.all.toList();

    pool = [...pool]..shuffle(_rng);

    if (config.countryCount != null && config.countryCount! < pool.length) {
      pool = pool.take(config.countryCount!).toList();
    }

    return _makeQuestions(pool, direction: config.direction);
  }
}

final customQuizProvider = NotifierProvider<CustomQuizNotifier, MCQuizState>(
  CustomQuizNotifier.new,
);

// ── Daily journey ─────────────────────────────────────────────────────────────

/// How many flags the daily set has.
const dailyCount = 10;

/// Ten flags picked from the date, so everyone gets the same set each day and
/// it works offline.
class DailyQuizNotifier extends MCQuizNotifier {
  @override
  List<QuizQuestion> buildQuestions() => dailyQuestions(clock());
}

/// The daily set for [day]: deterministic, so it is the same all day.
List<QuizQuestion> dailyQuestions(DateTime day) {
  final seed = day.year * 10000 + day.month * 100 + day.day;
  final rng = Random(seed);
  final pool = [...CountriesData.all]..shuffle(rng);
  return pool.take(dailyCount).map((correct) {
    final distractors = [...CountriesData.all]
      ..remove(correct)
      ..shuffle(rng);
    final options = [correct, ...distractors.take(3)]..shuffle(rng);
    return QuizQuestion(
      correct: correct,
      options: options,
      isFlagToName: rng.nextBool(),
    );
  }).toList();
}

final dailyQuizProvider = NotifierProvider<DailyQuizNotifier, MCQuizState>(
  DailyQuizNotifier.new,
);
