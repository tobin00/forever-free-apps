import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/countries.dart';
import '../models/country.dart';
import 'saved_quiz.dart';

/// A flashcard deck: cards you knew leave it, cards to practice come back a
/// few cards later.
class FlashcardState {
  /// Cards still to go; the first is the one showing.
  final List<Country> queue;
  final int total;
  final int knew;

  /// Different cards sent back to practice at least once.
  final Set<String> practiced;
  final bool isRevealed;

  const FlashcardState({
    required this.queue,
    required this.total,
    this.knew = 0,
    this.practiced = const {},
    this.isRevealed = false,
  });

  bool get isComplete => queue.isEmpty;
  Country get currentCountry => queue.first;

  /// Which card this is, counting each card you knew once.
  int get position => min(knew + 1, total);

  /// Cards not yet marked as known.
  int get stillPracticing => queue.length;

  Map<String, dynamic> toJson() => {
        'queue': [for (final c in queue) c.isoCode],
        'total': total,
        'knew': knew,
        'practiced': practiced.toList(),
      };

  /// Rebuilds a saved deck; throws [FormatException] if it does not fit.
  factory FlashcardState.fromJson(Map<String, dynamic> j) {
    final queue = [for (final iso in j['queue'] as List) countryForIso(iso as String)];
    if (queue.isEmpty) throw const FormatException('Saved deck is empty');
    return FlashcardState(
      queue: queue,
      total: j['total'] as int,
      knew: j['knew'] as int,
      practiced: {for (final iso in j['practiced'] as List? ?? const []) iso as String},
    );
  }

  FlashcardState copyWith({
    List<Country>? queue,
    int? knew,
    Set<String>? practiced,
    bool? isRevealed,
  }) =>
      FlashcardState(
        queue: queue ?? this.queue,
        total: total,
        knew: knew ?? this.knew,
        practiced: practiced ?? this.practiced,
        isRevealed: isRevealed ?? this.isRevealed,
      );
}

/// How many cards later a "practice again" card comes back.
const practiceGap = 5;

class FlashcardNotifier extends Notifier<FlashcardState> {
  @override
  FlashcardState build() {
    final shuffled = [...CountriesData.all]..shuffle(Random());
    return FlashcardState(queue: shuffled, total: shuffled.length);
  }

  /// Picks up a saved deck where it was left.
  void restore(FlashcardState saved) => state = saved;

  /// Forgets the saved deck, for a fresh start.
  Future<void> clearSaved() => SavedQuizStore.clear(SavedQuizStore.flashcards);

  void _persist() {
    if (state.isComplete) {
      SavedQuizStore.clear(SavedQuizStore.flashcards);
    } else {
      SavedQuizStore.save(SavedQuizStore.flashcards, state.toJson());
    }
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
    _persist();
  }

  /// The card comes back a few cards later.
  void practiceAgain() {
    if (state.isComplete) return;
    final card = state.queue.first;
    final rest = state.queue.sublist(1);
    final at = min(practiceGap, rest.length);
    state = state.copyWith(
      queue: [...rest.sublist(0, at), card, ...rest.sublist(at)],
      practiced: {...state.practiced, card.isoCode},
      isRevealed: false,
    );
    _persist();
  }

  /// Kept for older callers: the same as [knewIt].
  void next() => knewIt();
}

final flashcardProvider = NotifierProvider<FlashcardNotifier, FlashcardState>(
  FlashcardNotifier.new,
);
