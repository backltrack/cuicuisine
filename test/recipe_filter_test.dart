import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/models/recipe_filter.dart';

final plat = Tag(id: 'plat', name: 'Plat', category: 'Type de plat');
final dessert = Tag(id: 'dessert', name: 'Dessert', category: 'Type de plat');
final ete = Tag(id: 'ete', name: 'Été', category: 'Saison');

Recipe recipe(List<String> tags) => Recipe(id: tags.join(), name: 'r', preparationTime: 0, cookingTime: 0,
    waitingTime: 0, tags: tags, quantity: 4, recipeIngredients: [], steps: [], creationDate: DateTime(2026));

void main() {
  test('a condition: any of (OR), none of (NOT); ingredients ignore case and accents', () {
    final any = FilterCondition(items: [FilterItem.tag(plat), FilterItem.ingredient('Tomate')]);
    expect(any.matches(recipe(['plat']), {}), isTrue);
    expect(any.matches(recipe([]), {'tomate'}), isTrue);
    expect(any.matches(recipe(['dessert']), {'poivron'}), isFalse);

    final none = FilterCondition(items: [FilterItem.ingredient('Noisette'), FilterItem.ingredient('arachide')], exclude: true);
    expect(none.matches(recipe([]), {'chocolat'}), isTrue);
    expect(none.matches(recipe([]), {'noisette'}), isFalse);
    expect(FilterItem.ingredient('Crème') == FilterItem.ingredient('creme '), isTrue);
  });

  test('conditions are combined with AND: (plat OR dessert) AND (été)', () {
    final f = RecipeFilter()
      ..addCondition(FilterCondition(items: [FilterItem.tag(plat), FilterItem.tag(dessert)]))
      ..addCondition(FilterCondition(items: [FilterItem.tag(ete)]));
    expect(f.matches(recipe(['dessert', 'ete']), null), isTrue);
    expect(f.matches(recipe(['plat']), null), isFalse);
    expect(f.matches(recipe(['ete']), null), isFalse);
    expect(f.activeCount, 2);
  });

  test('basic mode: one simple condition per item, same AND as before', () {
    final f = RecipeFilter()
      ..toggleTag(plat)
      ..toggleTag(ete);
    expect(f.hasTag(plat), isTrue);
    expect(f.complexCount, 0);
    expect(f.matches(recipe(['plat', 'ete']), null), isTrue);
    expect(f.matches(recipe(['plat']), null), isFalse);
    f.toggleTag(plat);
    expect(f.hasTag(plat), isFalse);
    expect(f.conditions.length, 1);
  });

  test('back to basic keeps the simple conditions only; empty ones filter nothing', () {
    final f = RecipeFilter()
      ..toggleTag(ete)
      ..addCondition(FilterCondition(items: [FilterItem.tag(plat), FilterItem.tag(dessert)]))
      ..addCondition(FilterCondition(items: [FilterItem.tag(plat)], exclude: true))
      ..addCondition(FilterCondition());
    expect(f.complexCount, 2);
    expect(f.activeCount, 3, reason: 'the empty condition does not count');
    expect(f.matches(recipe(['ete', 'dessert']), null), isTrue);
    f.keepSimpleOnly();
    expect(f.conditions.map((c) => c.items.first.tag!.id), ['ete']);
  });

  test('copies are independent', () {
    final f = RecipeFilter()..addCondition(FilterCondition(items: [FilterItem.tag(plat)]));
    final draft = f.copy();
    draft.setExclude(draft.conditions.first, true);
    draft.setItems(draft.conditions.first, [FilterItem.tag(dessert)]);
    expect(f.conditions.first.exclude, isFalse);
    expect(f.conditions.first.items.first.tag!.id, 'plat');
  });
}
