import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category.dart';
import '../models/difficulty.dart';
import '../models/flashcard.dart';

class SupabaseContentDataSource {
  static const _flashcardColumns = 'id, text, category_id, difficulty';

  final SupabaseClient _client;

  SupabaseContentDataSource({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  // Retries are off in every query below. By default Supabase retries for
  // about 7 seconds, which delays the saved cards when there is no internet.

  Future<List<Category>> getCategories() async {
    final data = await _client
        .from('categories')
        .select('id, name, subtitle')
        .order('name')
        .retry(enabled: false);

    return data.map(Category.fromJson).toList();
  }

  Future<List<Flashcard>> getFlashcards({
    required String categoryId,
    required Difficulty difficulty,
  }) async {
    final data = await _client
        .from('flashcards')
        .select(_flashcardColumns)
        .eq('category_id', categoryId)
        .eq('difficulty', difficulty.name)
        .retry(enabled: false);

    return data.map(Flashcard.fromJson).toList();
  }

  Future<List<Flashcard>> getAllFlashcards() async {
    final data = await _client
        .from('flashcards')
        .select(_flashcardColumns)
        .retry(enabled: false);

    return data.map(Flashcard.fromJson).toList();
  }
}
