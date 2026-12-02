import '../models/data_model.dart';
import '../models/seasonal_produce.dart';
import 'keyword_matcher.dart';
import 'recipe_import_parser.dart';

/// Links recipe ingredients to the seasonal fruits and vegetables calendar.
class Seasonality {
  Seasonality._();

  /// Processed forms are not seasonal ("coulis de tomate", "raisins secs", "noix de muscade"...).
  static const Set<String> _excludedWords = {
    'concentre', 'coulis', 'concassee', 'pelee', 'sec', 'seche', 'surgele', 'conserve',
    'confit', 'confite', 'muscade', 'coco', 'poudre', 'sirop', 'confiture',
  };

  static final KeywordMatcher<Produce> _matcher = KeywordMatcher([
    for (final p in seasonalProduce) ...[
      (p.fr, p),
      (p.en, p),
      // English plurals in -ies ("strawberries") become "strawberrie" once normalized
      if (p.en.endsWith('y')) ('${p.en.substring(0, p.en.length - 1)}ies', p),
    ],
  ]);

  /// The fruit or vegetable an ingredient is made of, if any.
  static Produce? produceOf(String ingredientName) {
    final String normalized = RecipeImportParser.normalizeName(ingredientName);
    if (normalized.split(' ').any(_excludedWords.contains)) return null;
    return _matcher.matchNormalized(normalized);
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
