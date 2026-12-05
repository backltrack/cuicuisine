import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/utilities/recipe_links.dart';

void main() {
  test('ingredient name ↔ recipe name', () {
    expect(RecipeLinks.matches('pâte brisée', 'Pâte brisée'), isTrue);
    expect(RecipeLinks.matches('pâtes brisées', 'Pâte brisée maison'), isTrue, reason: 'plural, extra word');
    expect(RecipeLinks.matches('Pâte brisée au beurre', 'pâte brisée'), isTrue);
    expect(RecipeLinks.matches('pâte feuilletée', 'Pâte brisée'), isFalse);
    expect(RecipeLinks.matches('sel', 'Caramel au beurre salé'), isFalse, reason: 'whole words only');
    expect(RecipeLinks.matches('mayonnaise', 'Mayonnaise maison'), isTrue);
    expect(RecipeLinks.matches('œuf', 'Omelette'), isFalse);
    expect(RecipeLinks.matches('ai', 'Ail confit'), isFalse, reason: 'too short');
  });

  test('link kept in JSON, server names accepted', () {
    final i = Ingredient.fromJson({'bookIngredientId': 'b', 'quantity': 1, 'unitOverride': 'g', 'densityOverride': 1.1, 'recipeId': 'r1'});
    expect((i.unitOverride, i.densityOverride, i.recipeId), ('g', 1.1, 'r1'));
    expect(i.copy().recipeId, 'r1');
    expect(i.toJson()['recipeId'], 'r1');
    expect(Ingredient.fromJson({'bookIngredientId': 'b', 'quantity': 1, 'recipeId': ''}).recipeId, isNull);
  });
}
