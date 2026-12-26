import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/models/meal_plan_model.dart';
import 'package:cuicuisine/utilities/diet_constraints.dart';

List<String> flagged(List<String> ingredients, {List<String> diets = const [], List<String> excluded = const []}) =>
    DietChecker.check(ingredients, DietConstraints(diets: diets, excluded: excluded)).map((v) => v.ingredient).toList();

void main() {
  test('vegetarian', () {
    expect(flagged(['Lardons fumés', 'oignons', 'crème fraîche', 'Gruyère râpé'], diets: ['vegetarian']), ['Lardons fumés']);
    expect(flagged(['bouillon de volaille', 'bouillon de légumes'], diets: ['vegetarian']), ['bouillon de volaille']);
    expect(flagged(['steak végétal', 'saucisses végétales'], diets: ['vegetarian']), isEmpty);
    expect(flagged(['oignon haché', 'persil haché', 'noisettes rôties'], diets: ['vegetarian']), isEmpty);
    expect(flagged(['feuilles de gélatine', 'crevettes'], diets: ['vegetarian']), ['feuilles de gélatine', 'crevettes']);
    expect(flagged(['oeuf à la coque'], diets: ['vegetarian']), isEmpty);
  });

  test('vegan', () {
    expect(
      flagged(['beurre', 'lait de coco', 'lait', 'oeufs', 'miel', 'beurre de cacahuète', 'farine'], diets: ['vegan']),
      ['beurre', 'lait', 'oeufs', 'miel'],
    );
    expect(flagged(['parmesan', 'crème de soja', 'jambon'], diets: ['vegan']), ['parmesan', 'jambon']);
    expect(flagged(['oeuf à la coque'], diets: ['vegan']), ['oeuf à la coque']);
  });

  test('allergies and dislikes', () {
    expect(flagged(["piment d'Espelette", 'piment doux', 'poivron', 'harissa'], diets: ['no_chili']),
        ["piment d'Espelette", 'harissa']);
    expect(flagged(['comté', 'fromage blanc', 'beurre', 'mozzarella'], diets: ['no_cheese']), ['comté', 'mozzarella']);
    expect(flagged(['saumon fumé', 'moules', 'poulet', 'sauce nuoc mam'], diets: ['no_seafood']),
        ['saumon fumé', 'moules', 'sauce nuoc mam']);
    expect(flagged(['champignons de Paris', 'cèpes', 'truffes au chocolat'], diets: ['no_mushroom']),
        ['champignons de Paris', 'cèpes']);
    expect(flagged(["huile d'arachide", 'cacahuètes', 'noisettes'], diets: ['no_peanut']), ["huile d'arachide", 'cacahuètes']);
  });

  test('custom excluded ingredient: whole words, accents and plurals ignored', () {
    expect(flagged(['Coriandre fraîche', 'persil'], excluded: ['coriandre']), ['Coriandre fraîche']);
    expect(flagged(['céleri branche', 'sel de céleri', 'sel'], excluded: ['celeri']), ['céleri branche', 'sel de céleri']);
    expect(flagged(['pommes de terre', 'pomme'], excluded: ['pomme de terre']), ['pommes de terre']);
    expect(flagged(['ail', 'ailes de poulet'], excluded: ['ail']), ['ail']);
  });

  test('violations are reported per constraint, once per ingredient', () {
    final v = DietChecker.check(
      ['jambon', 'jambon', 'emmental'],
      const DietConstraints(diets: ['vegetarian', 'no_cheese'], excluded: ['jambon']),
    );
    expect(v.map((e) => e.toString()).toList(), ['vegetarian: jambon', 'no_cheese: emmental', 'jambon: jambon']);
    expect(DietChecker.check(['jambon'], const DietConstraints()), isEmpty);
  });

  test("a meal's constraints add to the menu's", () {
    final plan = MealPlan(id: 'p', name: 'Vacances', ownerId: 'u', startDate: '2026-07-01', endDate: '2026-07-07',
        diets: ['vegetarian'], excludedIngredients: ['Coriandre']);
    final meal = PlannedMeal(date: '2026-07-02', diets: ['vegetarian', 'no_peanut'], excludedIngredients: ['coriandre', 'céleri']);
    final effective = DietConstraints.effective(plan, meal);
    expect(effective.diets, ['vegetarian', 'no_peanut']);
    expect(effective.excluded, ['Coriandre', 'céleri']);
    expect(DietConstraints.effective(plan, null).length, 2);
  });

  test('JSON and copies keep the constraints; old data has none', () {
    final meal = PlannedMeal(date: '2026-07-02', diets: ['vegan'], excludedIngredients: ['ail']);
    final back = PlannedMeal.fromJson(meal.toJson());
    expect((back.diets, back.excludedIngredients).toString(), (['vegan'], ['ail']).toString());
    expect(meal.copy().excludedIngredients, ['ail']);
    expect(PlannedMeal.fromJson({'id': 'm', 'date': '2026-07-02'}).diets, isEmpty);

    final plan = MealPlan.fromJson({
      'id': 'p', 'name': 'n', 'ownerId': 'u', 'startDate': '2026-07-01', 'endDate': '2026-07-02',
      'diets': ['no_chili'], 'excludedIngredients': ['céleri'],
    });
    expect((plan.diets, plan.excludedIngredients).toString(), (['no_chili'], ['céleri']).toString());
    final other = MealPlan(id: 'p', name: 'n', ownerId: 'u', startDate: '2026-07-01', endDate: '2026-07-02')
      ..copyFromPlan(plan);
    expect(other.diets, ['no_chili']);
    expect(MealPlanUpdate(id: 'p', diets: [], excludedIngredients: ['ail']).toJson(),
        {'id': 'p', 'diets': [], 'excludedIngredients': ['ail']});
  });
}
