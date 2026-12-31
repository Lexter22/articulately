import '../models/flashcard.dart';

/// Shuffles [cards] and returns the first [count], or all if there are fewer.
List<Flashcard> prepareDeck(List<Flashcard> cards, int count) =>
    (List.of(cards)..shuffle()).take(count).toList();

/// Returns `true` when the preset option should be enabled.
///
/// If [presetCount] is null (the "All" option), returns `true` when
/// [availableCount] > 0.
/// Otherwise, returns `true` when [availableCount] >= [presetCount].
bool isPresetEnabled(int availableCount, int? presetCount) {
  if (presetCount == null) return availableCount > 0;
  return availableCount >= presetCount;
}
