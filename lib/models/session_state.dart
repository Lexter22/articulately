import 'difficulty.dart';

class SessionState {
  final Difficulty? difficulty;
  final String? categoryId;
  final int currentIndex;
  final Duration elapsed;
  final bool isComplete;
  /// IDs of cards the user marked as "not good" (swiped left).
  /// After the main deck finishes, these are replayed until the set is empty.
  final Set<String> badCardIds;
  /// IDs of cards the user marked as "got it" (swiped right).
  /// The session ends only when every card is in this set.
  final Set<String> goodCardIds;
  /// Number of cards in this session.
  final int totalCards;
  /// Whether we are currently in the "retry bad cards" round.
  final bool isRetryRound;

  /// Number of unique cards that entered a retry round (never decremented).
  final int retryCardCount;

  const SessionState({
    this.difficulty,
    this.categoryId,
    this.currentIndex = 0,
    this.elapsed = Duration.zero,
    this.isComplete = false,
    this.badCardIds = const {},
    this.goodCardIds = const {},
    this.totalCards = 0,
    this.isRetryRound = false,
    this.retryCardCount = 0,
  });

  /// Cards not marked "got it" yet, including skipped ones.
  int get remainingCount => totalCards - goodCardIds.length;

  SessionState copyWith({
    Difficulty? difficulty,
    String? categoryId,
    int? currentIndex,
    Duration? elapsed,
    bool? isComplete,
    Set<String>? badCardIds,
    Set<String>? goodCardIds,
    int? totalCards,
    bool? isRetryRound,
    int? retryCardCount,
  }) {
    return SessionState(
      difficulty: difficulty ?? this.difficulty,
      categoryId: categoryId ?? this.categoryId,
      currentIndex: currentIndex ?? this.currentIndex,
      elapsed: elapsed ?? this.elapsed,
      isComplete: isComplete ?? this.isComplete,
      badCardIds: badCardIds ?? this.badCardIds,
      goodCardIds: goodCardIds ?? this.goodCardIds,
      totalCards: totalCards ?? this.totalCards,
      isRetryRound: isRetryRound ?? this.isRetryRound,
      retryCardCount: retryCardCount ?? this.retryCardCount,
    );
  }
}
