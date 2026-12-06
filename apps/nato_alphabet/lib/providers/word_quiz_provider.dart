import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/common_words.dart';
import 'progress_provider.dart';

class WordQuizState {
  final String currentWord;
  final bool isRevealed;
  final List<String> recentWords; // rolling window to avoid repetition

  /// Whether [currentWord] is today's word from Home.
  final bool isDaily;

  /// The optional self-check after a reveal: true for "Got it all", false for
  /// "Missed some", null before either.
  final bool? checked;

  /// Words spelled in this visit, for the "Word 3" count.
  final int count;

  const WordQuizState({
    required this.currentWord,
    required this.isRevealed,
    required this.recentWords,
    this.isDaily = false,
    this.checked,
    this.count = 1,
  });

  WordQuizState copyWith({bool? isRevealed, bool? checked}) {
    return WordQuizState(
      currentWord: currentWord,
      isRevealed: isRevealed ?? this.isRevealed,
      recentWords: recentWords,
      isDaily: isDaily,
      checked: checked ?? this.checked,
      count: count,
    );
  }

  static WordQuizState initial() {
    final word = _pickRandom(const [], Random());
    return WordQuizState(
        currentWord: word, isRevealed: false, recentWords: [word]);
  }

  static String _pickRandom(List<String> recentWords, Random rng) {
    const all = CommonWords.words;
    // Prefer words not in recent history
    final available = all.where((w) => !recentWords.contains(w)).toList();
    final pool = available.isNotEmpty ? available : all;
    return pool[rng.nextInt(pool.length)];
  }
}

class WordQuizNotifier extends Notifier<WordQuizState> {
  final _rng = Random();

  @override
  WordQuizState build() => WordQuizState.initial();

  void reveal() {
    if (state.isRevealed) return;
    state = state.copyWith(isRevealed: true);
  }

  void next() {
    final recent = List<String>.from(state.recentWords);
    // Keep history to last 50 words to avoid repetition
    if (recent.length >= 50) recent.removeAt(0);
    final newWord = WordQuizState._pickRandom(recent, _rng);
    recent.add(newWord);
    state = WordQuizState(
      currentWord: newWord,
      isRevealed: false,
      recentWords: recent,
      count: state.count + 1,
    );
  }

  /// Shows today's word (from Home), unless it is already on screen.
  void startDaily(String word) {
    if (state.isDaily && state.currentWord == word) return;
    final recent = [...state.recentWords, word];
    state = WordQuizState(
      currentWord: word,
      isRevealed: false,
      recentWords:
          recent.length > 50 ? recent.sublist(recent.length - 50) : recent,
      isDaily: true,
      count: state.count + (state.isRevealed ? 1 : 0),
    );
  }

  /// The optional self-check after a reveal. "Got it all" counts every letter
  /// of the word towards the streak and known letters; "Missed some" counts
  /// nothing, as we can't tell which letters were missed.
  void check({required bool gotItAll}) {
    if (!state.isRevealed || state.checked != null) return;
    state = state.copyWith(checked: gotItAll);
    if (!gotItAll) return;
    final progress = ref.read(progressProvider.notifier);
    final round = progress.newRound();
    for (final letter in state.currentWord.split('').toSet()) {
      progress.record(letter, correct: true, round: round);
    }
    if (state.isDaily) progress.completeDaily();
  }
}

final wordQuizProvider =
    NotifierProvider<WordQuizNotifier, WordQuizState>(WordQuizNotifier.new);
