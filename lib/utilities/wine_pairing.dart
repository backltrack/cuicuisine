import 'dart:math';

import 'package:diacritic/diacritic.dart';

import '../database/database_mgr.dart';
import '../models/cellar_model.dart';
import '../models/data_model.dart';
import '../models/local_model.dart';
import '../models/meal_plan_model.dart';
import 'course_tags.dart';
import 'keyword_matcher.dart';
import 'wine_pairing_model.dart';

/// An ingredient of the dish with its estimated weight.
class DishIngredient {
  final String name;
  final double grams;

  const DishIngredient(this.name, [this.grams = 100]);
}

/// What a dish calls for: weight of each food category (sum = 1), and the
/// regional dish it is, if any.
class DishProfile {
  final Map<String, double> categories;
  final RegionalDish? regional;

  const DishProfile(this.categories, {this.regional});
}

/// A regional dish and its typical wine ("baeckeoffe" ↔ white from Alsace).
class RegionalDish {
  final String id;
  final List<String> dishKeywords;
  /// region / appellation names of the typical wines (normalized)
  final List<String> wineRegions;
  /// PLOC colors (normalized) of the typical wines
  final Set<String> colors;
  /// typical grapes (normalized), empty: any grape of the region
  final List<String> grapes;

  const RegionalDish(this.id, this.dishKeywords, this.wineRegions, this.colors, [this.grapes = const []]);
}

/// A wine proposed for a dish, with its compatibility (0-100 %).
class WineSuggestion {
  final CellarWine wine;
  final int compatibility;

  const WineSuggestion(this.wine, this.compatibility);
}

/// Wines of the user's cellar for a dish, with a compatibility percentage:
///
///   compatibility = 65 % pairing + 25 % apogee + 10 % age
///
/// Pairing (probabilistic, from the X-Wines dataset):
/// - the dish is a mix of food categories (beef, poultry, rich fish, soft
///   cheese...), each ingredient weighted by its quantity and its importance
///   (a meat counts more than a vegetable);
/// - a wine has, for each category, the share of wines of its grapes (and type)
///   that go with it, compared with the average wine (lift): see [dataScore];
/// - for a regional dish, the typical wine gets a strong bonus and the others
///   lose 20 %: a white from Alsace for a baeckeoffe; a red from Alsace is not
///   typical (the region alone is not enough).
/// Apogee: in the window 1, past it .8, unknown .7, 1 year before .4, 2 years
/// before .2, earlier 0. Age: from the youngest (0) to the oldest (1).
///
/// A wine whose pairing is below [minPairing] is never proposed; only wines
/// reaching [minCompatibility] are shown, best first, [maxSuggestions] at most.
class WinePairing {
  WinePairing._();

  static const int maxSuggestions = 3;

  // weights of the compatibility (sum = 1)
  static const double _pairingWeight = .65, _apogeeWeight = .25, _ageWeight = .10;

  /// Regional dish: its typical wine is the perfect match (pairing 1). When the
  /// cellar has one, the other wines keep only [_notTypicalShare] of their data
  /// score, so that a white from Alsace beats any red (even from Alsace) for a
  /// baeckeoffe, even before its apogee. Without one, they keep
  /// [_noTypicalShare]: a tartiflette still gets a good white.
  static const double _notTypicalShare = .6, _noTypicalShare = .85;

  /// Dessert: a dry red or white is rarely good, whatever the data says.
  static const double _dryWithDessert = .5;
  static const Set<String> _dryTypes = {'Red', 'White'};

  /// Below this pairing score, a wine does not go with the dish at all.
  static const double minPairing = .4;

  /// Strong flavors weigh like this quantity at least (15 g of curry are not negligible).
  static const double _flavorMinGrams = 200;
  static const Set<String> _flavorCategories = {'spicy'};

  /// Minimum compatibility of a proposed wine (0-1).
  static const double minCompatibility = .60;

  /// Importance of the food categories in the dish (a meat decides more than a vegetable).
  static const Map<String, double> _importance = {
    'beef': 1, 'lamb': 1, 'veal': 1, 'pork': 1, 'poultry': 1, 'game': 1, 'cured_meat': 1,
    'lean_fish': 1, 'rich_fish': 1, 'shellfish': 1,
    'soft_cheese': .8, 'hard_cheese': .8, 'goat_cheese': .8, 'blue_cheese': .9,
    'spicy': .7, 'mushrooms': .6, 'pasta': .5, 'vegetarian': .3,
  };
  static const Set<String> _dessertCategories = {'sweet_dessert', 'fruit_dessert'};
  static const Set<String> _sweetTypes = {'Dessert', 'Dessert/Port'};
  static const Set<String> _sweetFriendly = {'sweet_dessert', 'fruit_dessert', 'blue_cheese', 'appetizer'};

  /// Regional dishes and their typical wines. Keywords are matched in the
  /// ingredients and in the recipe name.
  static const List<RegionalDish> regionalDishes = [
    RegionalDish('alsace', ['choucroute', 'baeckeoffe', 'baekeoffe', 'flammekueche', 'tarte flambée', 'coq au riesling',
        'munster', 'spaetzle', 'bibeleskaes', 'presskopf'], ['alsace'], {'blanc', 'effervescent'},
        ['riesling', 'sylvaner', 'pinot gris', 'pinot blanc', 'gewurztraminer', 'muscat', 'auxerrois']),
    RegionalDish('savoie', ['tartiflette', 'raclette', 'fondue savoyarde', 'fondue', 'reblochon', 'diot', 'croziflette',
        'beaufort', 'berthoud', 'pela'], ['savoie', 'bugey', 'chignin', 'apremont', 'abymes', 'roussette'], {'blanc'},
        ['jacquere', 'altesse', 'roussette', 'chasselas', 'bergeron', 'roussanne', 'gringet']),
    RegionalDish('jura', ['comté', 'morbier', "mont d'or", 'vin jaune', 'cancoillotte', 'morteau', 'poulet au vin jaune',
        'croûte aux morilles'], ['jura', 'arbois', 'chateau chalon', 'etoile'], {'blanc', 'rouge'},
        ['savagnin', 'chardonnay', 'poulsard', 'trousseau']),
    RegionalDish('bourgogne_rouge', ['bourguignon', 'boeuf bourguignon', 'meurette', 'coq au vin'],
        ['bourgogne', 'volnay', 'pommard', 'beaune', 'nuits', 'gevrey', 'givry', 'mercurey', 'santenay', 'chambolle'],
        {'rouge'}, ['pinot noir']),
    RegionalDish('bourgogne_blanc', ['escargot', 'jambon persillé', 'gougère', 'époisses', 'blanquette'],
        ['bourgogne', 'chablis', 'macon', 'meursault', 'pouilly', 'saint veran', 'rully'], {'blanc'}, ['chardonnay', 'aligote']),
    RegionalDish('lyon', ['andouillette', 'saucisson brioché', 'quenelle', 'cervelle de canut', 'tablier de sapeur'],
        ['beaujolais', 'morgon', 'fleurie', 'brouilly', 'julienas', 'chenas', 'moulin a vent', 'regnie', 'saint amour', 'chiroubles'],
        {'rouge'}, ['gamay']),
    RegionalDish('sud_ouest', ['cassoulet', 'confit de canard', 'garbure', 'axoa', 'poule au pot', 'magret'],
        ['sud ouest', 'cahors', 'madiran', 'gaillac', 'fronton', 'marcillac', 'irouleguy', 'bergerac', 'saint mont'],
        {'rouge'}, ['tannat', 'malbec', 'cot', 'negrette', 'fer servadou', 'cabernet franc']),
    RegionalDish('provence_mer', ['bouillabaisse', 'aïoli', 'brandade', 'bourride', 'pissaladière'],
        ['provence', 'cassis', 'bandol', 'palette', 'bellet'], {'blanc', 'rose'}),
    RegionalDish('provence_terre', ['daube provençale', 'ratatouille', 'tian', 'pistou', 'tapenade'],
        ['provence', 'bandol', 'languedoc', 'roussillon', 'rhone', 'corse'], {'rouge', 'rose'},
        ['grenache', 'mourvedre', 'syrah', 'cinsault', 'carignan']),
    RegionalDish('italie', ['risotto', 'osso buco', 'lasagne', 'carbonara', 'pesto', 'polenta', 'saltimbocca', 'vitello'],
        ['italie', 'italy', 'piemonte', 'toscana', 'veneto', 'marche', 'puglia', 'sicilia', 'campania', 'abruzzo'],
        {'rouge', 'blanc'}),
  ];

  static final KeywordMatcher<RegionalDish> _regionalMatcher = KeywordMatcher([
    for (final dish in regionalDishes)
      for (final keyword in dish.dishKeywords) (keyword, dish),
  ]);

  static String normalizeColor(String color) => removeDiacritics(color.toLowerCase().trim());
  static String _norm(String s) => WinePairingModel.normalizeGrape(s);

  // ── Dish side ──────────────────────────────────────────────────────

  /// What the dish calls for, null when nothing decides the wine (no ingredient,
  /// or no ingredient that matters for wine: no suggestion).
  static DishProfile? profile(
    Iterable<DishIngredient> ingredients, {
    String recipeName = '',
    String course = 'main',
    String customCourse = '',
    WinePairingModel? model,
  }) {
    final m = model ?? WinePairingModel.instance;
    final list = ingredients.where((i) => i.name.trim().isNotEmpty).toList();
    if (m == null || list.isEmpty) return null;
    // the recipe name only tells a regional dish
    final RegionalDish? regional =
        [if (recipeName.isNotEmpty) recipeName, ...list.map((i) => i.name)].map(_regionalMatcher.match).whereType<RegionalDish>().firstOrNull;

    if (course == 'other' && removeDiacritics(customCourse.toLowerCase()).contains('aperitif')) {
      return DishProfile(const {'appetizer': 1}, regional: regional);
    }

    final Map<String, double> weights = {};
    for (final ingredient in list) {
      final String? category = m.categoryOf(ingredient.name);
      // "none": cooking wine, dough, stock... known not to matter for the wine
      if (category == null || !m.categories.contains(category)) continue;
      final bool dessertCategory = _dessertCategories.contains(category);
      if (course == 'dessert' ? !dessertCategory : dessertCategory) continue;
      final double importance = course == 'dessert' ? 1 : (_importance[category] ?? .3);
      // bigger quantities decide more, with diminishing returns
      final double grams = _flavorCategories.contains(category) ? max(ingredient.grams, _flavorMinGrams) : ingredient.grams;
      weights[category] = (weights[category] ?? 0) + importance * sqrt(max(grams, 1));
    }
    if (course == 'dessert' && weights.isEmpty) weights['sweet_dessert'] = 1;
    if (weights.isEmpty) return null;
    final double total = weights.values.fold(0, (a, b) => a + b);
    return DishProfile(weights.map((k, v) => MapEntry(k, v / total)), regional: regional);
  }

  // ── Wine side ──────────────────────────────────────────────────────

  /// Sweet wines labelled "Blanc" in PLOC.
  static const List<String> _sweetMarkers = [
    'moelleux', 'vendanges tardives', 'selection de grains nobles', 'sauternes', 'barsac', 'monbazillac', 'loupiac',
    'coteaux du layon', 'bonnezeaux', 'quarts de chaume', 'jurancon doux', 'passito',
  ];

  /// X-Wines type of a cellar wine (from the PLOC color).
  static String wineType(CellarWine wine) {
    final String color = normalizeColor(wine.color);
    final String text = _norm('${wine.name} ${wine.appellation} ${wine.grapes.join(' ')}');
    if (color == 'blanc' && (text.contains('asti') || text.contains('moscato'))) return 'Sparkling'; // Moscato d'Asti
    if (color == 'blanc' && _sweetMarkers.any(text.contains)) return 'Dessert';
    switch (color) {
      case 'rouge':
        return 'Red';
      case 'rose':
        return 'Rosé';
      case 'effervescent':
        return 'Sparkling';
      case 'liquoreux':
        return 'Dessert';
      case 'mute':
        return 'Dessert/Port';
      default:
        return 'White'; // blanc, orange
    }
  }

  /// Share of wines like this one (grapes + type) going with each food category.
  static Map<String, double> wineShares(CellarWine wine, WinePairingModel m) {
    final String type = wineType(wine);
    final Map<String, double> typeShares = m.typeShares[type] ?? const {};
    // grapes with their part ("59% Cabernet Sauvignon"), equal parts when unknown
    final parts = <(String, double)>[
      for (final g in wine.grapes) (g, double.tryParse(RegExp(r'(\d+)\s*%').firstMatch(g)?.group(1) ?? '') ?? 0),
    ];
    final double declared = parts.fold(0, (a, p) => a + p.$2);
    final result = <String, double>{};
    double covered = 0;
    for (final (grape, part) in parts) {
      final double weight = declared > 0 ? part / 100 : 1 / parts.length;
      final stats = m.grape(grape, type);
      if (stats == null || weight <= 0) continue;
      covered += weight;
      stats.$2.forEach((c, s) => result[c] = (result[c] ?? 0) + weight * s);
    }
    // what the known grapes do not cover: the wine type statistics
    final double rest = (1 - covered).clamp(0, 1).toDouble();
    if (rest > 0) typeShares.forEach((c, s) => result[c] = (result[c] ?? 0) + rest * s);
    return result;
  }

  /// Lift of 3 (recommended 3 times more often than the average wine) = 100 %.
  static const double _strongMatch = .75;

  /// How much this wine is recommended for the dish compared with the average
  /// wine (0-1). For each food category, lift = share of these wines / share of
  /// all wines, softened by lift / (lift + 1): average wine .5, lift 3 .75,
  /// lift 0.2 .17; weighted by the place of each category in the dish.
  static double dataScore(Map<String, double> dish, Map<String, double> shares, WinePairingModel m) {
    double raw = 0;
    dish.forEach((category, weight) {
      final double base = m.baseShares[category] ?? 0;
      if (base <= 0) return;
      final double lift = (shares[category] ?? 0) / base;
      raw += weight * lift / (lift + 1);
    });
    return min(1, raw / _strongMatch);
  }

  static bool _inRegion(CellarWine wine, RegionalDish dish) {
    final String place = _norm('${wine.appellation} ${wine.region} ${wine.name} ${wine.country}');
    return dish.wineRegions.any((r) => place.contains(_norm(r)));
  }

  /// How typical the wine is for a regional dish (0-1): region + color + grape.
  static double typicality(CellarWine wine, RegionalDish dish) {
    // a red from Alsace is not typical of a baeckeoffe: the region alone is not enough
    if (!_inRegion(wine, dish) || !dish.colors.contains(normalizeColor(wine.color))) return 0;
    // a Moscato d'Asti (labelled "Blanc") is no typical white for a risotto
    final String type = wineType(wine);
    if (_sweetTypes.contains(type) || (type == 'Sparkling' && !dish.colors.contains('effervescent'))) return 0;
    if (dish.grapes.isEmpty || wine.grapes.isEmpty) return 1;
    final grapes = wine.grapes.map(_norm);
    return grapes.any((g) => dish.grapes.any((t) => g.contains(_norm(t)))) ? 1 : .7;
  }

  /// How well the wine goes with the dish (0-1).
  static double pairingScore(CellarWine wine, DishProfile profile, WinePairingModel m, {bool typicalInCellar = true}) {
    final String type = wineType(wine);
    // a sweet wine only goes with desserts, blue cheeses and foie gras, whatever else it is listed with
    final Map<String, double> dish = _sweetTypes.contains(type)
        ? {for (final e in profile.categories.entries) if (_sweetFriendly.contains(e.key)) e.key: e.value}
        : profile.categories;
    double data = dataScore(dish, wineShares(wine, m), m);
    final bool dessert = profile.categories.keys.every(_dessertCategories.contains);
    if (dessert && _dryTypes.contains(type)) data *= _dryWithDessert;
    if (profile.regional == null) return data;
    final double typical = typicality(wine, profile.regional!);
    return typical + (1 - typical) * (typicalInCellar ? _notTypicalShare : _noTypicalShare) * data;
  }

  /// Drinking window (0-1): in the window 1, past it .8, unknown .7,
  /// 1 year before it .4, 2 years before .2, earlier 0.
  static double apogeeScore(CellarWine wine, int year) {
    if (wine.apogeeFrom == null) return .7;
    final int yearsBefore = wine.apogeeFrom! - year;
    if (yearsBefore == 1) return .4;
    if (yearsBefore == 2) return .2;
    if (yearsBefore > 2) return 0;
    if (wine.apogeeTo != null && wine.apogeeTo! < year) return .8;
    return 1;
  }

  /// Up to [maxSuggestions] wines of [wines] for [profile], with their compatibility.
  static List<WineSuggestion> suggest(Iterable<CellarWine> wines, DishProfile? profile, {int? year, WinePairingModel? model}) {
    final m = model ?? WinePairingModel.instance;
    if (profile == null || m == null) return [];
    final int now = year ?? DateTime.now().year;
    final inStock = wines.where((w) => w.stock > 0).toList();
    final bool typicalInCellar = profile.regional != null && inStock.any((w) => typicality(w, profile.regional!) > 0);
    final candidates = [
      for (final w in inStock) (w, pairingScore(w, profile, m, typicalInCellar: typicalInCellar)),
    ].where((c) => c.$2 >= minPairing).toList();
    if (candidates.isEmpty) return [];

    // age: relative to the possible wines, the oldest = 1
    final vintages = candidates.map((c) => c.$1.vintageYear).whereType<int>();
    final int? oldest = vintages.isEmpty ? null : vintages.reduce(min);
    final int? newest = vintages.isEmpty ? null : vintages.reduce(max);
    double ageScore(CellarWine w) {
      final int? v = w.vintageYear;
      if (v == null || oldest == null || newest == null) return 0;
      return newest == oldest ? 1 : (newest - v) / (newest - oldest);
    }

    final scored = candidates
        .map((c) => (c.$1, _pairingWeight * c.$2 + _apogeeWeight * apogeeScore(c.$1, now) + _ageWeight * ageScore(c.$1)))
        .where((s) => s.$2 >= minCompatibility)
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return scored.take(maxSuggestions).map((s) => WineSuggestion(s.$1, (s.$2 * 100).round())).toList();
  }

  // ── App data ───────────────────────────────────────────────────────

  /// Estimated weight of an ingredient (grams): mass units converted, volumes
  /// with the density (else 1), a piece ~100 g, a pinch / drop ~1 g, no quantity ~5 g.
  static double estimateGrams(double? quantity, String unit, double density) {
    if (quantity == null || quantity <= 0) return 5;
    final units = Unit('fr');
    if (unit.isEmpty || unit == 'none') return quantity * 100;
    if (units.masses.unitList.contains(unit)) return quantity * units.getConversionFactorForUnit(unit, 'g', 0);
    if (units.volumes.aliasesList.contains(unit)) {
      final double ml = quantity * units.getConversionFactorForUnit(unit, 'mL', 0);
      return ml * (density > 0 ? density : 1);
    }
    return quantity; // pinch, drop, cap, glass...: small
  }

  /// Wines of the cellars chosen for the suggestions (all by default).
  static List<CellarWine> get _cellarWines {
    final wines = DatabaseMgr().localMgr.getCellar()?.wines ?? const <CellarWine>[];
    final Set<String> excluded = DatabaseMgr().localMgr.loadExcludedCellars();
    if (excluded.isEmpty) return wines;
    return wines.where((w) => w.cellars.any((c) => !excluded.contains(c))).toList();
  }

  static Iterable<DishIngredient> _ingredientsOf(Recipe recipe) => recipe.recipeIngredients
      .map((i) => DishIngredient(i.getName(), estimateGrams(i.quantity, i.getUnit(), i.getDensity())));

  static List<WineSuggestion> forRecipe(Recipe recipe) {
    if (_cellarWines.isEmpty) return [];
    final (String, String) course =
        CourseTags.courseOfRecipe(recipe, DatabaseMgr().localMgr.findBookForRecipe(recipe.id)) ?? ('main', '');
    return suggest(
      _cellarWines,
      profile(_ingredientsOf(recipe), recipeName: recipe.name, course: course.$1, customCourse: course.$2),
    );
  }

  /// For a menu meal: its main dishes decide (else its other dishes).
  static List<WineSuggestion> forMeal(PlannedMeal meal) {
    if (_cellarWines.isEmpty || meal.dishes.isEmpty) return [];
    final mains = meal.dishes.where((d) => d.course == 'main').toList();
    final dishes = mains.isNotEmpty ? mains : meal.dishes;
    final PlannedDish first = dishes.first;
    final ingredients = <DishIngredient>[
      for (final dish in dishes)
        if (DatabaseMgr().localMgr.getRecipe(dish.recipeId) case final Recipe recipe) ..._ingredientsOf(recipe),
    ];
    return suggest(
      _cellarWines,
      profile(ingredients, recipeName: dishes.map((d) => d.recipeName).join(' '), course: first.course, customCourse: first.customCourse),
    );
  }
}
