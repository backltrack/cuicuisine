import 'recipe_import_parser.dart';

/// Finds which keyword an ingredient name contains, as whole words, after the
/// same normalization as everywhere else (lowercase, no accents, singular, no
/// articles). The longest keyword wins: "pomme de terre" beats "pomme".
/// Used by the aisles, the seasonal calendar and the wine pairing.
class KeywordMatcher<T> {
  final List<(List<String>, T)> _keywords = [];

  /// [entries]: natural keywords ("crème fraîche") and the value they mean.
  KeywordMatcher(Iterable<(String, T)> entries) {
    for (final (keyword, value) in entries) {
      final String normalized = RecipeImportParser.normalizeName(keyword);
      if (normalized.isNotEmpty) _keywords.add((normalized.split(' '), value));
    }
    _keywords.sort((a, b) {
      final byWords = b.$1.length.compareTo(a.$1.length);
      return byWords != 0 ? byWords : b.$1.join(' ').length.compareTo(a.$1.join(' ').length);
    });
  }

  /// Value of the best keyword found in [name], null if none.
  T? match(String name) => matchNormalized(RecipeImportParser.normalizeName(name));

  /// Most words first ("pomme de terre" beats "pomme"); for the same number of
  /// words, the leftmost one, i.e. the head noun in French ("tomates cerises"
  /// is a tomato); then the longest.
  T? matchNormalized(String normalizedName) {
    final List<String> words = normalizedName.split(' ');
    T? best;
    int bestWords = 0, bestPosition = 1 << 30, bestLength = 0;
    for (final (keyword, value) in _keywords) {
      if (keyword.length < bestWords) break; // sorted by number of words
      for (int i = 0; i + keyword.length <= words.length; i++) {
        bool found = true;
        for (int j = 0; j < keyword.length; j++) {
          if (words[i + j] != keyword[j]) {
            found = false;
            break;
          }
        }
        if (!found) continue;
        final int length = keyword.join(' ').length;
        if (keyword.length > bestWords ||
            i < bestPosition ||
            (i == bestPosition && length > bestLength)) {
          best = value;
          bestWords = keyword.length;
          bestPosition = i;
          bestLength = length;
        }
        break; // leftmost occurrence of this keyword
      }
    }
    return best;
  }
}
