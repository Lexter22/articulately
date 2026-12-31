import 'package:articulately/data/supabase_content_data_source.dart';
import 'package:articulately/models/category.dart';
import 'package:articulately/models/difficulty.dart';
import 'package:articulately/models/flashcard.dart';

/// Stands in for Supabase. Set [online] to false to act like a lost connection.
class FakeContentDataSource implements SupabaseContentDataSource {
  FakeContentDataSource({required this.cards});

  final List<Flashcard> cards;
  bool online = true;

  void _requireConnection() {
    if (!online) throw Exception('No connection');
  }

  @override
  Future<List<Category>> getCategories() async {
    _requireConnection();
    return const [
      Category(id: 'warmups', name: 'Warm-ups', subtitle: 'General'),
      Category(id: 'snacks', name: 'Snacks', subtitle: 'S and Z'),
    ];
  }

  @override
  Future<List<Flashcard>> getFlashcards({
    required String categoryId,
    required Difficulty difficulty,
  }) async {
    _requireConnection();
    return cards
        .where((c) => c.categoryId == categoryId && c.difficulty == difficulty)
        .toList();
  }

  @override
  Future<List<Flashcard>> getAllFlashcards() async {
    _requireConnection();
    return cards;
  }
}

List<Flashcard> fakeCards(
  int count, {
  String categoryId = 'warmups',
  Difficulty difficulty = Difficulty.easy,
}) => List.generate(
  count,
  (i) => Flashcard(
    id: '$categoryId-${difficulty.name}-$i',
    text: '$categoryId ${difficulty.name} card $i',
    categoryId: categoryId,
    difficulty: difficulty,
  ),
);
