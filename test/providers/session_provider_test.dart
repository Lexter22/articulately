import 'package:articulately/models/achievement_badge.dart';
import 'package:articulately/models/difficulty.dart';
import 'package:articulately/models/flashcard.dart';
import 'package:articulately/providers/session_provider.dart';
import 'package:flutter_test/flutter_test.dart';

List<Flashcard> _cards(int count) => List.generate(
  count,
  (i) => Flashcard(
    id: 'card-$i',
    text: 'Card number $i',
    categoryId: 'warmups',
    difficulty: Difficulty.easy,
  ),
);

SessionNotifier _startedSession(int cardCount) =>
    SessionNotifier()
      ..startSessionWithDeck(Difficulty.easy, 'warmups', _cards(cardCount));

void main() {
  group('skipping with Next', () {
    test('does not finish a session with unrated cards', () {
      final session = _startedSession(3)
        ..nextCard()
        ..nextCard()
        ..nextCard();

      expect(session.state.isComplete, isFalse);
      expect(session.state.remainingCount, 3);
    });

    test('brings back only the cards that were skipped', () {
      final session = _startedSession(3)
        ..markGood()
        ..nextCard()
        ..markGood();

      expect(session.state.isComplete, isFalse);
      expect(session.activeDeck.map((c) => c.id), ['card-1']);
    });

    test('finishes once the skipped cards are rated', () {
      final session = _startedSession(2)
        ..nextCard()
        ..markGood()
        ..markGood();

      expect(session.state.isComplete, isTrue);
      expect(session.state.remainingCount, 0);
    });

    test('does not count a skipped card as a retry', () {
      final session = _startedSession(2)
        ..nextCard()
        ..markGood()
        ..markGood();

      expect(session.state.retryCardCount, 0);
    });

    test('does not drop a card already marked "Not yet"', () {
      final session = _startedSession(2)
        ..markBad()
        ..prevCard()
        ..nextCard()
        ..markGood();

      expect(session.state.isComplete, isFalse);
      expect(session.activeDeck.map((c) => c.id), ['card-0']);
    });
  });

  group('rating by swipe', () {
    test('all "Got it" finishes with Gold', () {
      final session = _startedSession(2)
        ..markGood()
        ..markGood();

      expect(session.state.isComplete, isTrue);
      expect(
        AchievementBadge.tierFor(session.state.retryCardCount).tier,
        BadgeTier.gold,
      );
    });

    test('a "Not yet" card replays until it is marked "Got it"', () {
      final session = _startedSession(2)
        ..markBad()
        ..markGood();
      expect(session.state.isRetryRound, isTrue);
      expect(session.activeDeck.map((c) => c.id), ['card-0']);

      session.markBad();
      expect(session.state.isComplete, isFalse);

      session.markGood();
      expect(session.state.isComplete, isTrue);
      expect(session.state.retryCardCount, 1);
    });
  });

  test('totalCards is the number of cards in this session', () {
    expect(_startedSession(5).state.totalCards, 5);
  });

  test('trying again keeps the same cards and clears the ratings', () {
    final session = _startedSession(2)
      ..markGood()
      ..markGood()
      ..resetSession();

    expect(session.state.isComplete, isFalse);
    expect(session.state.totalCards, 2);
    expect(session.state.remainingCount, 2);
  });
}
