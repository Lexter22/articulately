import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/difficulty.dart';
import '../models/flashcard.dart';
import '../models/flashcard_set.dart';
import '../models/session_state.dart';

class SessionNotifier extends StateNotifier<SessionState> {
  /// The original ordered deck.
  List<Flashcard> _originalCards = [];
  /// The current active deck (either original or retry round).
  List<Flashcard> _activeDeck = [];

  SessionNotifier() : super(const SessionState());

  List<Flashcard> get activeDeck => _activeDeck;

  void startSession(Difficulty difficulty, String categoryId, FlashcardSet flashcardSet) {
    _originalCards = List.of(flashcardSet.cards);
    _activeDeck = List.of(_originalCards);
    state = SessionState(
      difficulty: difficulty,
      categoryId: categoryId,
      currentIndex: 0,
      elapsed: Duration.zero,
      isComplete: false,
      badCardIds: const {},
      isRetryRound: false,
      totalCards: _originalCards.length,
    );
  }

  /// Start a session with a pre-built list of flashcards (e.g. a shuffled/trimmed deck).
  void startSessionWithDeck(Difficulty difficulty, String categoryId, List<Flashcard> cards) {
    _originalCards = List.of(cards);
    _activeDeck = List.of(_originalCards);
    state = SessionState(
      difficulty: difficulty,
      categoryId: categoryId,
      currentIndex: 0,
      elapsed: Duration.zero,
      isComplete: false,
      badCardIds: const {},
      isRetryRound: false,
      totalCards: _originalCards.length,
    );
  }

  /// Swipe right — mark current card as good and advance.
  void markGood() {
    final cardId = _activeDeck[state.currentIndex].id;
    state = state.copyWith(
      goodCardIds: {...state.goodCardIds, cardId},
      badCardIds: {...state.badCardIds}..remove(cardId),
    );
    _advance();
  }

  /// Swipe left — mark current card as bad and advance.
  void markBad() {
    final cardId = _activeDeck[state.currentIndex].id;
    // Count a retry only when a card is first added to badCardIds.
    final isNewRetry = !state.badCardIds.contains(cardId);
    state = state.copyWith(
      goodCardIds: {...state.goodCardIds}..remove(cardId),
      badCardIds: {...state.badCardIds, cardId},
      retryCardCount: state.retryCardCount + (isNewRetry ? 1 : 0),
    );
    _advance();
  }

  /// Arrow button — skip the current card without rating it.
  /// Skipped cards come back at the end of the round.
  void nextCard() => _advance();

  void prevCard() {
    if (state.currentIndex == 0) return;
    state = state.copyWith(currentIndex: state.currentIndex - 1);
  }

  void _advance() {
    if (state.currentIndex < _activeDeck.length - 1) {
      // Still cards left in this round — just move forward.
      state = state.copyWith(currentIndex: state.currentIndex + 1);
      return;
    }

    if (state.remainingCount == 0) {
      // All cards mastered — session complete.
      state = state.copyWith(isComplete: true);
      return;
    }

    // Replay the cards that are not marked good yet.
    _activeDeck = _originalCards
        .where((c) => !state.goodCardIds.contains(c.id))
        .toList();
    state = state.copyWith(currentIndex: 0, isRetryRound: true);
  }

  void resetSession() {
    _activeDeck = List.of(_originalCards);
    state = state.copyWith(
      currentIndex: 0,
      isComplete: false,
      badCardIds: const {},
      goodCardIds: const {},
      isRetryRound: false,
      retryCardCount: 0,
    );
  }

  void exitSession() {
    _originalCards = [];
    _activeDeck = [];
    state = const SessionState();
  }
}

final sessionProvider =
    StateNotifierProvider<SessionNotifier, SessionState>((ref) {
  return SessionNotifier();
});
