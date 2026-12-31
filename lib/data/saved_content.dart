import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../models/flashcard.dart';

/// The copy of all categories and cards kept on the device for offline use.
class SavedContent {
  static const _key = 'saved_content';

  final List<Category> categories;
  final List<Flashcard> flashcards;

  const SavedContent({required this.categories, required this.flashcards});

  /// Returns null when nothing has been saved yet.
  static Future<SavedContent?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return null;

    final json = jsonDecode(text) as Map<String, dynamic>;
    return SavedContent(
      categories: (json['categories'] as List)
          .cast<Map<String, dynamic>>()
          .map(Category.fromJson)
          .toList(),
      flashcards: (json['flashcards'] as List)
          .cast<Map<String, dynamic>>()
          .map(Flashcard.fromJson)
          .toList(),
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'categories': categories.map((c) => c.toJson()).toList(),
        'flashcards': flashcards.map((c) => c.toJson()).toList(),
      }),
    );
  }
}
