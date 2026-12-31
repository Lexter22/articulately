import 'dart:async';

import '../models/category.dart';
import '../models/difficulty.dart';
import '../models/flashcard.dart';
import '../models/flashcard_set.dart';
import 'saved_content.dart';
import 'supabase_content_data_source.dart';

/// Loads content from Supabase and falls back to the copy saved on the device
/// when Supabase cannot be reached.
class ContentRepository {
  final SupabaseContentDataSource _dataSource;
  bool _savedThisRun = false;

  ContentRepository({SupabaseContentDataSource? dataSource})
      : _dataSource = dataSource ?? SupabaseContentDataSource();

  Future<List<Category>> getCategories() async {
    try {
      final categories = await _dataSource.getCategories();
      unawaited(_saveForOffline(categories));
      return categories;
    } catch (_) {
      final saved = await SavedContent.load();
      if (saved == null) rethrow;
      return saved.categories;
    }
  }

  Future<FlashcardSet?> getFlashcardSet(
    String categoryId,
    Difficulty difficulty,
  ) async {
    List<Flashcard> cards;
    try {
      cards = await _dataSource.getFlashcards(
        categoryId: categoryId,
        difficulty: difficulty,
      );
    } catch (_) {
      final saved = await SavedContent.load();
      if (saved == null) rethrow;
      cards = saved.flashcards
          .where((c) => c.categoryId == categoryId && c.difficulty == difficulty)
          .toList();
    }
    if (cards.isEmpty) return null;
    return FlashcardSet(categoryId: categoryId, difficulty: difficulty, cards: cards);
  }

  /// Saves every card, so sets that were never opened also work offline.
  Future<void> _saveForOffline(List<Category> categories) async {
    if (_savedThisRun) return;
    _savedThisRun = true;
    try {
      final flashcards = await _dataSource.getAllFlashcards();
      await SavedContent(categories: categories, flashcards: flashcards).save();
    } catch (_) {
      // The user is not waiting for this. The next category load tries again.
      _savedThisRun = false;
    }
  }
}
