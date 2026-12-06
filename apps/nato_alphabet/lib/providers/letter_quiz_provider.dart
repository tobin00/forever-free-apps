import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/nato_alphabet.dart';
import 'progress_provider.dart';

class LetterQuizState {
  final List<String> shuffledLetters;
  final int currentIndex;
  final bool isRevealed;

  /// The optional self-check per letter: true for "Knew it", false for
  /// "Not yet". Letters skipped with Next have no entry.
  final Map<String, bool> ratings;

  /// Letters that became known in this round.
  final List<String> newlyKnown;

  /// This round's number for the progress record; 0 until the first rating.
  final int round;

  const LetterQuizState({
    required this.shuffledLetters,
    required this.currentIndex,
    required this.isRevealed,
    this.ratings = const {},
    this.newlyKnown = const [],
    this.round = 0,
  });

  bool get isComplete => currentIndex >= shuffledLetters.length;
  String? get currentLetter =>
      isComplete ? null : shuffledLetters[currentIndex];
  String? get currentNatoWord =>
      currentLetter == null ? null : NatoData.lookup[currentLetter];

  /// The current card's rating, if it has one.
  bool? get currentRating =>
      currentLetter == null ? null : ratings[currentLetter];

  int get rightCount => ratings.values.where((r) => r).length;

  /// Letters marked "Not yet", in the order they came up.
  List<String> get misses => [
        for (final l in shuffledLetters)
          if (ratings[l] == false) l
      ];

  /// 1-based progress (1 = showing first card, 26 = showing last card).
  int get progress => min(currentIndex + 1, shuffledLetters.length);
  int get total => shuffledLetters.length;

  LetterQuizState copyWith({
    int? currentIndex,
    bool? isRevealed,
    Map<String, bool>? ratings,
    List<String>? newlyKnown,
    int? round,
  }) {
    return LetterQuizState(
      shuffledLetters: shuffledLetters,
      currentIndex: currentIndex ?? this.currentIndex,
      isRevealed: isRevealed ?? this.isRevealed,
      ratings: ratings ?? this.ratings,
      newlyKnown: newlyKnown ?? this.newlyKnown,
      round: round ?? this.round,
    );
  }

  static LetterQuizState initial() {
    final letters = NatoData.entries.map((e) => e.letter).toList()
      ..shuffle(Random());
    return LetterQuizState(
        shuffledLetters: letters, currentIndex: 0, isRevealed: false);
  }
}

class LetterQuizNotifier extends Notifier<LetterQuizState> {
  @override
  LetterQuizState build() => LetterQuizState.initial();

  void reveal() {
    if (state.isComplete) return;
    state = state.copyWith(isRevealed: true);
  }

  void next() {
    if (state.isComplete) return;
    state =
        state.copyWith(currentIndex: state.currentIndex + 1, isRevealed: false);
  }

  /// The optional "Knew it" / "Not yet" after a reveal. Counts towards the
  /// streak and known letters. Returns true when the letter became known.
  bool rate({required bool knewIt}) {
    final letter = state.currentLetter;
    if (letter == null ||
        !state.isRevealed ||
        state.ratings.containsKey(letter)) {
      return false;
    }
    final progress = ref.read(progressProvider.notifier);
    final round = state.round == 0 ? progress.newRound() : state.round;
    final newlyKnown = progress.record(letter, correct: knewIt, round: round);
    state = state.copyWith(
      round: round,
      ratings: {...state.ratings, letter: knewIt},
      newlyKnown: newlyKnown ? [...state.newlyKnown, letter] : null,
    );
    return newlyKnown;
  }

  void restart() {
    state = LetterQuizState.initial();
  }
}

final letterQuizProvider =
    NotifierProvider<LetterQuizNotifier, LetterQuizState>(
        LetterQuizNotifier.new);
