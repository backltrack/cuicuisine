import '../models/data_model.dart';
import '../models/seasonal_produce.dart';
import 'recipe_import_parser.dart';

/// Links recipe ingredients to the seasonal fruits and vegetables calendar.
class Seasonality {
  Seasonality._();

  /// Processed forms are not seasonal ("coulis de tomate", "raisins secs", "noix de muscade"...).
  static const Set<String> _excludedWords = {
    'concentre', 'coulis', 'concassee', 'pelee', 'sec', 'seche', 'surgele', 'conserve',
    'confit', 'confite', 'muscade', 'coco', 'poudre', 'sirop', 'confiture',
  };

  static List<(List<String>, Produce)>? _keywords;

  /// Normalized names (FR + EN) as word lists, longest first.
  static List<(List<String>, Produce)> get _sortedKeywords {
    if (_keywords != null) return _keywords!;
    final list = <(List<String>, Produce)>[];
    for (final p in seasonalProduce) {
      // English plurals in -ies ("strawberries") become "strawberrie" once normalized
      final String? iesPlural = p.en.endsWith('y') ? '${p.en.substring(0, p.en.length - 1)}ies' : null;
      // (no null-aware collection element: build_runner's analyzer is older than Flutter's)
      for (final name in {p.fr, p.en, if (iesPlural != null) iesPlural}) {
        final n = RecipeImportParser.normalizeName(name);
        if (n.isNotEmpty) list.add((n.split(' '), p));
      }
    }
    list.sort((a, b) => b.$1.length.compareTo(a.$1.length));
    return _keywords = list;
  }

  /// The fruit or vegetable an ingredient is made of, if any.
  static Produce? produceOf(String ingredientName) {
    final List<String> words = RecipeImportParser.normalizeName(ingredientName).split(' ');
    if (words.any(_excludedWords.contains)) return null;
    for (final (keyword, produce) in _sortedKeywords) {
      for (int i = 0; i + keyword.length <= words.length; i++) {
        bool match = true;
        for (int j = 0; j < keyword.length; j++) {
          if (words[i + j] != keyword[j]) {
            match = false;
            break;
          }
        }
        if (match) return produce;
      }
    }
    return null;
  }

  /// Seasonal fruits and vegetables of a recipe (year-round ones are ignored).
  static Set<Produce> seasonalProducesOf(Recipe recipe) => recipe.recipeIngredients
      .map((ing) => produceOf(ing.getName()))
      .whereType<Produce>()
      .where((p) => !p.allYear)
      .toSet();

  /// A recipe is "in season" when it uses at least one seasonal fruit or
  /// vegetable and all of them are in season this month.
  static bool isInSeason(Recipe recipe, int month) {
    final produces = seasonalProducesOf(recipe);
    return produces.isNotEmpty && produces.every((p) => p.inSeason(month));
  }

  static List<Produce> producesOfMonth(int month) =>
      seasonalProduce.where((p) => p.inSeason(month)).toList();
}
