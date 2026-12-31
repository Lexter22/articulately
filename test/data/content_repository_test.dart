import 'package:articulately/data/content_repository.dart';
import 'package:articulately/models/difficulty.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes.dart';

void main() {
  late FakeContentDataSource source;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    source = FakeContentDataSource(
      cards: [
        ...fakeCards(3),
        ...fakeCards(2, categoryId: 'snacks', difficulty: Difficulty.hard),
      ],
    );
  });

  /// Opens the category list once online, then drops the connection and
  /// returns a new repository, as if the app was closed and reopened.
  Future<ContentRepository> reopenOffline() async {
    await ContentRepository(dataSource: source).getCategories();
    await pumpEventQueue();
    source.online = false;
    return ContentRepository(dataSource: source);
  }

  test('shows the saved categories when offline', () async {
    final repo = await reopenOffline();

    final categories = await repo.getCategories();

    expect(categories.map((c) => c.id), ['warmups', 'snacks']);
    expect(categories.first.name, 'Warm-ups');
    expect(categories.first.subtitle, 'General');
  });

  test('opens a set offline that was never opened online', () async {
    final repo = await reopenOffline();

    final cards = await repo.getFlashcards('snacks', Difficulty.hard);

    expect(cards.map((c) => c.text), [
      'snacks hard card 0',
      'snacks hard card 1',
    ]);
  });

  test('returns no cards offline for an empty set', () async {
    final repo = await reopenOffline();

    expect(await repo.getFlashcards('snacks', Difficulty.easy), isEmpty);
  });

  test('reports the error when offline with nothing saved', () async {
    source.online = false;
    final repo = ContentRepository(dataSource: source);

    expect(repo.getCategories(), throwsException);
    expect(repo.getFlashcards('warmups', Difficulty.easy), throwsException);
  });

  test('uses the newest cards when online', () async {
    await ContentRepository(dataSource: source).getCategories();
    await pumpEventQueue();
    source.cards.removeWhere((c) => c.categoryId == 'warmups');

    final repo = ContentRepository(dataSource: source);

    expect(await repo.getFlashcards('warmups', Difficulty.easy), isEmpty);
  });
}
