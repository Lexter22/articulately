import 'difficulty.dart';

class Flashcard {
  final String id;
  final String text;
  final String categoryId;
  final Difficulty difficulty;

  const Flashcard({
    required this.id,
    required this.text,
    required this.categoryId,
    required this.difficulty,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) => Flashcard(
    id: json['id'] as String,
    text: (json['text'] as String?) ?? '',
    categoryId: json['category_id'] as String,
    difficulty: DifficultyParsing.fromString(
      json['difficulty'] as String? ?? '',
    ),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'category_id': categoryId,
    'difficulty': difficulty.name,
  };
}
