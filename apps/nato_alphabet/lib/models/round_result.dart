/// What the results screen shows after a round of flashcards or the voice
/// quiz.
class RoundResult {
  /// "letters" or "voice": which best score this round competes with.
  final String kind;

  /// Letters marked right ("Knew it", or said correctly).
  final int right;

  /// Letters that got an answer either way. Flashcards may be skipped without
  /// one, so this can be less than [cards].
  final int answered;

  /// Cards in the round (26).
  final int cards;

  /// Letters to practice next, in the order they came up.
  final List<String> misses;

  /// Letters that became known in this round.
  final List<String> newlyKnown;

  /// The best score before this round (0 if none).
  final int previousBest;

  const RoundResult({
    required this.kind,
    required this.right,
    required this.answered,
    this.cards = 26,
    this.misses = const [],
    this.newlyKnown = const [],
    this.previousBest = 0,
  });

  bool get isNewBest => right > previousBest && previousBest > 0;

  /// Where "Go again" goes.
  String get againRoute => kind == 'voice' ? '/voice-quiz' : '/letter-quiz';
}
