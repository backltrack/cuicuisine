import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/models/update_model.dart';

/// groups as text: records holding lists do not compare by content
List<String> g(List<(String?, List<int>)> groups) => [for (final (n, i) in groups) '$n:${i.join(',')}'];

Ingredient ing(String id) => Ingredient(bookIngredientId: id, quantity: 1);

void main() {
  final ings = [ing('sel'), ing('farine'), ing('beurre'), ing('creme'), ing('sucre')];
  final sections = [IngredientSection(name: 'Pâte', start: 1), IngredientSection(name: 'Sauce', start: 3)];

  test('groups: before the first category, then each category', () {
    expect(g(IngredientSection.group(sections, 5)), ['null:0', 'Pâte:1,2', 'Sauce:3,4']);
    expect(g(IngredientSection.group([], 3)), ['null:0,1,2']);
    expect(g(IngredientSection.group([IngredientSection(name: 'Glaçage', start: 3)], 3)), ['null:0,1,2', 'Glaçage:'],
        reason: 'empty category kept (ingredients to come)');
    expect(g(IngredientSection.group([IngredientSection(name: 'A', start: 9)], 2)), ['null:0,1', 'A:'],
        reason: 'positions beyond the list (ingredients removed elsewhere) are clamped');
  });

  test('edition list: interleave and split back', () {
    final items = IngredientSection.interleave(ings, sections);
    expect(items.map((i) => i is Ingredient ? i.bookIngredientId : '# ${(i as IngredientSection).name}'),
        ['sel', '# Pâte', 'farine', 'beurre', '# Sauce', 'creme', 'sucre']);
    // move "sucre" above the "Sauce" title
    items.insert(4, items.removeAt(6));
    final (ingredients, newSections) = IngredientSection.split(items);
    expect(ingredients.map((i) => i.bookIngredientId), ['sel', 'farine', 'beurre', 'sucre', 'creme']);
    expect(newSections.map((s) => (s.name, s.start)), [('Pâte', 1), ('Sauce', 4)]);
  });

  test('JSON and updates keep the categories, ingredients unchanged', () {
    final json = {
      'id': 'r', 'name': 'Tarte', 'pictures': [], 'preparationTime': 0, 'cookingTime': 0, 'waitingTime': 0,
      'tags': [], 'quantity': 1, 'recipeIngredients': [ings[0].toJson()], 'steps': [], 'comments': [],
      'creationDate': '2026-01-01T00:00:00Z', 'lastUpdate': '2026-01-01T00:00:00Z',
      'ingredientSections': [{'name': 'Pâte', 'start': 0}],
    };
    final r = Recipe.fromJson(json);
    expect(r.ingredientSections.single.name, 'Pâte');
    expect(Recipe.fromJson({...json}..remove('ingredientSections')).ingredientSections, isEmpty, reason: 'older recipes');
    expect(ings[0].toJson().containsKey('section'), isFalse, reason: 'the ingredient object is not changed');
    r.copyFromUpdate(RecipeUpdate(id: 'r', name: 'x'));
    expect(r.ingredientSections, hasLength(1), reason: 'other updates keep them');
    expect(RecipeUpdate(id: 'r', ingredientSections: sections).toJson()['ingredientSections'],
        [{'name': 'Pâte', 'start': 1}, {'name': 'Sauce', 'start': 3}]);
  });
}
