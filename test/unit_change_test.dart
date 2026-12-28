import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/models/local_model.dart';
import 'package:cuicuisine/utilities/unit_change.dart';

Ingredient ing(double? q, {String? unit, double? density}) =>
    Ingredient(bookIngredientId: 'b', quantity: q, unitOverride: unit, densityOverride: density, recipeId: 'r');

UnitChange change(String from, String to, {double density = 0}) =>
    UnitChange(Unit('fr'), oldUnit: from, newUnit: to, density: density);

void main() {
  test('same family: the quantity is converted, the recipe keeps following the book', () {
    final a = change('g', 'kg').adapt(ing(200))!;
    expect((a.quantity, a.unitOverride, a.recipeId), (0.2, null, 'r'));
    expect(change('cL', 'L').adapt(ing(30))!.quantity, 0.3, reason: 'no 0.30000000000000004');
    expect(change('cac', 'mL').adapt(ing(2))!.quantity, 10);
    expect(change('ml', 'cL').adapt(ing(50))!.quantity, 5, reason: 'case ignored');
  });

  test('mass ↔ volume with a density: converted (the recipe density first)', () {
    expect(change('cL', 'g', density: 1).adapt(ing(10))!.quantity, closeTo(100, 1e-6));
    expect(change('cL', 'g', density: 1).adapt(ing(10, density: .5))!.quantity, closeTo(50, 1e-6));
  });

  test('not convertible: the recipe keeps the old unit as its own', () {
    final a = change('g', 'none').adapt(ing(200))!;
    expect((a.quantity, a.unitOverride), (200.0, 'g'));
    expect(change('cL', 'g').adapt(ing(10))!.unitOverride, 'cL', reason: 'no density');
    expect(change('none', 'g').adapt(ing(3))!.unitOverride, 'none');
  });

  test('not affected: own unit, no quantity, same unit', () {
    expect(change('g', 'kg').adapt(ing(200, unit: 'tasse')), isNull);
    expect(change('g', 'kg').adapt(ing(null)), isNull);
    expect(change('g', 'kg').adapt(ing(0)), isNull);
    expect(change('mL', 'ml').adapt(ing(5)), isNull);
    expect(change('g', 'g').changes, isFalse);
  });
}
