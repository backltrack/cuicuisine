import '../database/database_mgr.dart';
import '../models/data_model.dart';
import '../models/meal_plan_model.dart';
import 'keyword_matcher.dart';
import 'recipe_import_parser.dart';

/// Built-in diets and allergies, stored by key on menus and meals.
const List<String> dietKeys = [
  'vegetarian',
  'vegan',
  'no_chili',
  'no_cheese',
  'no_seafood',
  'no_mushroom',
  'no_peanut',
];

/// Diets of a menu, plus those of one of its meals.
/// [excluded]: custom "without ..." ingredients, as typed by the user.
class DietConstraints {
  final List<String> diets;
  final List<String> excluded;

  const DietConstraints({this.diets = const [], this.excluded = const []});

  bool get isEmpty => diets.isEmpty && excluded.isEmpty;
  int get length => diets.length + excluded.length;

  factory DietConstraints.ofPlan(MealPlan plan) =>
      DietConstraints(diets: plan.diets, excluded: plan.excludedIngredients);

  factory DietConstraints.ofMeal(PlannedMeal meal) =>
      DietConstraints(diets: meal.diets, excluded: meal.excludedIngredients);

  /// The menu's constraints and the meal's own ones.
  factory DietConstraints.effective(MealPlan plan, PlannedMeal? meal) =>
      meal == null ? DietConstraints.ofPlan(plan) : DietConstraints.ofPlan(plan).merge(DietConstraints.ofMeal(meal));

  DietConstraints merge(DietConstraints other) {
    final Set<String> seen = {for (final e in excluded) RecipeImportParser.normalizeName(e)};
    return DietConstraints(
      diets: [...diets, for (final d in other.diets) if (!diets.contains(d)) d],
      excluded: [...excluded, for (final e in other.excluded) if (seen.add(RecipeImportParser.normalizeName(e))) e],
    );
  }
}

/// An ingredient that breaks a constraint: [diet] (built-in key) or
/// [excluded] (custom ingredient) is set.
class DietViolation {
  final String? diet;
  final String? excluded;
  final String ingredient;

  const DietViolation({this.diet, this.excluded, required this.ingredient});

  @override
  bool operator ==(Object other) =>
      other is DietViolation && other.diet == diet && other.excluded == excluded && other.ingredient == ingredient;

  @override
  int get hashCode => Object.hash(diet, excluded, ingredient);

  @override
  String toString() => '${diet ?? excluded}: $ingredient';
}

/// Finds the ingredients of a recipe that break diets or allergies, from their
/// names only (whole words, accents and plurals ignored, like the aisles).
/// It is a hint: a name that says nothing ("pâte brisée" bought ready-made,
/// "bouillon") can hide an ingredient; the dictionary leans to flagging.
class DietChecker {
  DietChecker._();

  /// Ingredients of a recipe breaking [constraints], including those of the
  /// recipes its ingredients are linked to ("pâte brisée" → its recipe).
  /// [names]: book ingredient id → name ([ingredientNames]), to check many
  /// recipes at once; looked up one by one otherwise.
  static List<DietViolation> checkRecipe(Recipe recipe, DietConstraints constraints, {Map<String, String>? names}) {
    if (constraints.isEmpty) return const [];
    return check(_ingredientNames(recipe, names, {}), constraints);
  }

  /// Book ingredient id → name, for all the books on this device.
  static Map<String, String> ingredientNames() => {
    for (final book in DatabaseMgr().localMgr.getUserBooks())
      for (final bi in book.bookIngredients) bi.id: bi.name,
  };

  static List<String> _ingredientNames(Recipe recipe, Map<String, String>? index, Set<String> visited) {
    if (!visited.add(recipe.id)) return const [];
    final localMgr = DatabaseMgr().localMgr;
    final names = <String>[];
    for (final ingredient in recipe.recipeIngredients) {
      final String? name = index != null
          ? index[ingredient.bookIngredientId]
          : localMgr.getBookIngredient(ingredient.bookIngredientId)?.name;
      if (name != null) names.add(name);
      final Recipe? linked = ingredient.recipeId == null ? null : localMgr.getRecipe(ingredient.recipeId!);
      if (linked != null) names.addAll(_ingredientNames(linked, index, visited));
    }
    return names;
  }

  /// Pure part: [ingredientNames] against [constraints], each (constraint,
  /// ingredient) once, in the order of the constraints.
  static List<DietViolation> check(Iterable<String> ingredientNames, DietConstraints constraints) {
    if (constraints.isEmpty) return const [];
    final List<(String, String)> names = [
      for (final n in ingredientNames) (n, RecipeImportParser.normalizeName(n)),
    ];
    final result = <DietViolation>[];
    for (final diet in constraints.diets) {
      final KeywordMatcher<bool>? matcher = _matchers[diet];
      if (matcher == null) continue;
      final Set<String> found = {};
      for (final (name, normalized) in names) {
        if (matcher.matchNormalized(normalized) == true && found.add(normalized)) {
          result.add(DietViolation(diet: diet, ingredient: name));
        }
      }
    }
    for (final excluded in constraints.excluded) {
      final matcher = KeywordMatcher<bool>([(excluded, true)]);
      final Set<String> found = {};
      for (final (name, normalized) in names) {
        if (matcher.matchNormalized(normalized) == true && found.add(normalized)) {
          result.add(DietViolation(excluded: excluded, ingredient: name));
        }
      }
    }
    return result;
  }

  // ── Dictionary ───────────────────────────────────────────────────────
  // Forbidden keywords → true; exceptions → false. The keyword with the most
  // words wins: "lait de coco" (allowed) beats "lait" (forbidden).

  static const List<String> _meat = [
    'viande', 'boeuf', 'veau', 'porc', 'agneau', 'mouton', 'poulet', 'volaille', 'dinde', 'canard', 'oie',
    'pintade', 'caille', 'pigeon', 'lapin', 'gibier', 'chevreuil', 'sanglier', 'cerf', 'cheval',
    'jambon', 'lardon', 'bacon', 'pancetta', 'coppa', 'speck', 'bresaola', 'chorizo', 'saucisse', 'saucisson',
    'salami', 'mortadelle', 'rosette', 'merguez', 'chipolata', 'knack', 'cervelas', 'andouille', 'andouillette',
    'boudin', 'rillette', 'pâté de campagne', 'pâté en croûte', 'terrine de campagne', 'foie gras', 'foie',
    'magret', 'confit de canard', 'gésier', 'rognon', 'tripe', 'ris de veau', 'joue', 'jarret', 'paleron',
    'bavette', 'entrecôte', 'faux-filet', 'onglet', 'steak', 'escalope', 'côte de porc', 'côtelette',
    'filet mignon', 'échine', 'travers', 'poitrine fumée', 'poitrine de porc', 'blanc de poulet', 'aiguillette',
    'cuisse de poulet', 'viande hachée', 'nduja', 'saindoux', 'graisse de canard',
    'graisse d\'oie', 'bouillon de volaille', 'bouillon de poule', 'bouillon de boeuf', 'fond de volaille',
    'fond de veau', 'gélatine', 'feuille de gélatine',
    'meat', 'beef', 'pork', 'chicken', 'lamb', 'ham', 'sausage', 'turkey', 'duck', 'veal', 'gelatin',
  ];

  static const List<String> _seafood = [
    'poisson', 'saumon', 'thon', 'cabillaud', 'morue', 'colin', 'lieu', 'merlu', 'merlan', 'truite', 'sardine',
    'maquereau', 'hareng', 'anchois', 'sole', 'dorade', 'daurade', 'bar', 'loup de mer', 'lotte', 'raie',
    'rouget', 'turbot', 'flétan', 'églefin', 'haddock', 'espadon', 'bonite', 'saint-pierre', 'sandre', 'brochet',
    'perche', 'carpe', 'anguille', 'tilapia', 'pangasius', 'rascasse', 'grondin', 'brandade', 'surimi',
    'tarama', 'caviar', 'oeufs de lump', 'oeufs de saumon', 'fumet de poisson', 'bouillon de poisson',
    'nuoc mam', 'sauce poisson', 'sauce de poisson', 'sauce huître', 'dashi', 'katsuobushi', 'bonite séchée',
    'sauce worcestershire',
    'crustacé', 'fruits de mer', 'crevette', 'gambas', 'langoustine', 'langouste', 'homard', 'crabe',
    'tourteau', 'araignée de mer', 'écrevisse', 'pâte de crevette',
    'moule', 'huître', 'palourde', 'coque', 'bulot', 'bigorneau', 'saint-jacques', 'noix de saint-jacques',
    'pétoncle', 'oursin', 'calamar', 'calmar', 'encornet', 'seiche', 'poulpe', 'chipiron',
    'fish', 'salmon', 'tuna', 'cod', 'anchovy', 'shrimp', 'prawn', 'crab', 'lobster', 'mussel', 'oyster',
    'squid', 'seafood', 'fish sauce',
  ];

  /// "oeuf à la coque" is not a cockle
  static const List<String> _notSeafood = ['oeuf à la coque', 'oeuf coque'];

  static const List<String> _cheese = [
    'fromage', 'fromage râpé', 'gruyère', 'emmental', 'comté', 'beaufort', 'abondance', 'parmesan',
    'parmigiano', 'grana padano', 'pecorino', 'mozzarella', 'burrata', 'scamorza', 'provolone', 'ricotta',
    'mascarpone', 'gorgonzola', 'taleggio', 'fontina', 'chèvre', 'bûche de chèvre', 'crottin', 'feta',
    'halloumi', 'reblochon', 'raclette', 'tomme', 'cantal', 'salers', 'saint-nectaire', 'morbier', 'munster',
    'maroilles', 'époisses', 'camembert', 'brie', 'coulommiers', 'roquefort', 'bleu d\'auvergne', 'fourme',
    'saint-marcellin', 'vacherin', 'mont d\'or', 'mimolette', 'gouda', 'edam', 'cheddar', 'manchego',
    'ossau-iraty', 'cancoillotte', 'boursin', 'fromage frais', 'cream cheese', 'philadelphia', 'paneer',
    'cottage cheese', 'cheese', 'parmesan cheese',
  ];

  /// fresh dairy, not "cheese" in the everyday sense
  static const List<String> _notCheese = ['fromage blanc', 'petit suisse', 'faisselle'];

  static const List<String> _animalProducts = [
    'lait', 'lait entier', 'lait écrémé', 'lait concentré', 'lait en poudre', 'beurre', 'beurre doux',
    'beurre demi-sel', 'ghee', 'crème', 'crème fraîche', 'crème liquide', 'crème épaisse', 'chantilly',
    'crème anglaise', 'babeurre', 'lactosérum', 'yaourt', 'fromage blanc', 'petit suisse', 'faisselle',
    'oeuf', 'jaune d\'oeuf', 'blanc d\'oeuf', 'miel', 'meringue', 'mayonnaise', 'brioche', 'chocolat au lait',
    'chocolat blanc', 'biscuit cuillère', 'boudoir', 'pâte brisée', 'pâte feuilletée', 'pâte sablée',
    'milk', 'butter', 'cream', 'egg', 'yogurt', 'honey',
  ];

  static const List<String> _veganOk = [
    'lait de coco', 'lait d\'amande', 'lait de soja', 'lait d\'avoine', 'lait de riz', 'lait végétal',
    'crème de coco', 'crème de soja', 'crème d\'avoine', 'crème végétale', 'crème de marron',
    'crème de cassis', 'crème de balsamique', 'yaourt de soja', 'yaourt végétal', 'beurre de cacahuète',
    'beurre de cacao', 'beurre végétal', 'beurre de karité', 'margarine', 'fromage végétal',
    'coconut milk', 'almond milk', 'soy milk', 'oat milk', 'peanut butter', 'cocoa butter',
  ];

  static const List<String> _vegetarianOk = [
    'bouillon de légumes', 'steak végétal', 'steak de soja', 'haché végétal', 'saucisse végétale',
    'viande végétale', 'jambon végétal', 'gélatine végétale', 'fond de légumes',
  ];

  static const List<String> _chili = [
    'piment', 'piment d\'espelette', 'piment de cayenne', 'cayenne', 'piment oiseau', 'piment fort',
    'piment frais', 'piment séché', 'pili-pili', 'chili', 'harissa', 'tabasco', 'sriracha', 'sambal',
    'jalapeño', 'chipotle', 'gochujang', 'paprika fort', 'paprika piquant', 'chorizo fort', 'merguez',
    'pâte de curry rouge', 'pâte de curry vert', 'curry rouge', 'curry vert', 'nduja', 'sauce piquante',
    'chili pepper', 'hot sauce', 'cayenne pepper',
  ];

  static const List<String> _notChili = ['piment doux'];

  static const List<String> _mushroom = [
    'champignon', 'champignon de paris', 'champignon noir', 'cèpe', 'bolet', 'girolle', 'chanterelle',
    'morille', 'shiitake', 'shitake', 'pleurote', 'trompette de la mort', 'pied de mouton', 'mousseron',
    'coulemelle', 'russule', 'enoki', 'shimeji', 'portobello', 'truffe', 'huile de truffe', 'duxelles',
    'mushroom', 'truffle',
  ];

  static const List<String> _notMushroom = ['truffe au chocolat', 'truffe en chocolat', 'truffe chocolat'];

  static const List<String> _peanut = [
    'arachide', 'huile d\'arachide', 'cacahuète', 'cacahouète', 'beurre de cacahuète', 'beurre d\'arachide',
    'pâte d\'arachide', 'sauce satay', 'satay', 'peanut', 'peanut butter', 'peanut oil',
  ];

  static KeywordMatcher<bool> _build(List<List<String>> forbidden, [List<List<String>> allowed = const []]) =>
      KeywordMatcher([
        for (final list in forbidden)
          for (final k in list) (k, true),
        for (final list in allowed)
          for (final k in list) (k, false),
      ]);

  static final Map<String, KeywordMatcher<bool>> _matchers = {
    'vegetarian': _build([_meat, _seafood], [_vegetarianOk, _notSeafood]),
    'vegan': _build([_meat, _seafood, _cheese, _animalProducts], [_vegetarianOk, _veganOk]),
    'no_chili': _build([_chili], [_notChili]),
    'no_cheese': _build([_cheese], [_notCheese]),
    'no_seafood': _build([_seafood], [_notSeafood]),
    'no_mushroom': _build([_mushroom], [_notMushroom]),
    'no_peanut': _build([_peanut]),
  };
}
