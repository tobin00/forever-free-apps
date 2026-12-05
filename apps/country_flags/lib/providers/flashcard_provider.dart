import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/countries.dart';
import '../models/country.dart';

/// A flashcard deck: cards you knew leave it, cards to practise come back a
/// few cards later.
class FlashcardState {
  /// Cards still to go; the first is the one showing.
  final List<Country> queue;
  final int total;
  final int knew;

  /// Different cards sent back to practise at least once.
  final Set<String> practised;
  final bool isRevealed;

  const FlashcardState({
    required this.queue,
    required this.total,
    this.knew = 0,
    this.practised = const {},
    this.isRevealed = false,
  });

  bool get isComplete => queue.isEmpty;
  Country get currentCountry => queue.first;

  /// Which card this is, counting each card you knew once.
  int get position => min(knew + 1, total);

  FlashcardState copyWith({
    List<Country>? queue,
    int? knew,
    Set<String>? practised,
    bool? isRevealed,
  }) =>
      FlashcardState(
        queue: queue ?? this.queue,
        total: total,
        knew: knew ?? this.knew,
        practised: practised ?? this.practised,
        isRevealed: isRevealed ?? this.isRevealed,
      );
}

/// How many cards later a "practise again" card comes back.
const practiseGap = 5;

class FlashcardNotifier extends Notifier<FlashcardState> {
  @override
  FlashcardState build() {
    final shuffled = [...CountriesData.all]..shuffle(Random());
    return FlashcardState(queue: shuffled, total: shuffled.length);
  }

  void flip() => state = state.copyWith(isRevealed: !state.isRevealed);

  void reveal() => state = state.copyWith(isRevealed: true);

  /// The card is known: it leaves the deck.
  void knewIt() {
    if (state.isComplete) return;
    state = state.copyWith(
      queue: state.queue.sublist(1),
      knew: state.knew + 1,
      isRevealed: false,
    );
  }

  /// The card comes back a few cards later.
  void practiseAgain() {
    if (state.isComplete) return;
    final card = state.queue.first;
    final rest = state.queue.sublist(1);
    final at = min(practiseGap, rest.length);
    state = state.copyWith(
      queue: [...rest.sublist(0, at), card, ...rest.sublist(at)],
      practised: {...state.practised, card.isoCode},
      isRevealed: false,
    );
  }

  /// Kept for older callers: the same as [knewIt].
  void next() => knewIt();
}

final flashcardProvider = NotifierProvider<FlashcardNotifier, FlashcardState>(
  FlashcardNotifier.new,
);
