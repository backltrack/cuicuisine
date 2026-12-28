import '../models/data_model.dart';
import '../models/local_model.dart';
import 'shopping_merger.dart';

/// Keeps recipes right when the unit of a book ingredient changes: their
/// quantities are stored without unit, the unit comes from the book unless the
/// recipe has its own ([Ingredient.unitOverride]).
class UnitChange {
  final Unit unitMgr;
  final String oldUnit;
  final String newUnit;
  /// new density of the book ingredient (used when the recipe has none)
  final double density;

  UnitChange(this.unitMgr, {required this.oldUnit, required this.newUnit, required this.density});

  late final ShoppingMerger _units = ShoppingMerger(unitMgr);

  bool get changes => _units.canonicalUnit(oldUnit) != _units.canonicalUnit(newUnit);

  bool _isMass(String u) => unitMgr.masses.unitList.contains(u);
  bool _isVolume(String u) => unitMgr.volumes.unitList.contains(u);

  /// The ingredient as it must become, null when it is not affected (own
  /// unit, no quantity, same unit). Convertible units (g → kg, cL → L, mass
  /// ↔ volume with a density): converted quantity. Otherwise (g → pièce):
  /// the recipe keeps the old unit as its own.
  Ingredient? adapt(Ingredient ingredient) {
    if (!changes) return null;
    if (ingredient.unitOverride != null && ingredient.unitOverride!.isNotEmpty) return null;
    final double? quantity = ingredient.quantity;
    if (quantity == null || quantity == 0) return null;

    final String from = _units.canonicalUnit(oldUnit);
    final String to = _units.canonicalUnit(newUnit);
    final double d = (ingredient.densityOverride ?? 0) > 0 ? ingredient.densityOverride! : density;
    final bool sameFamily = (_isMass(from) && _isMass(to)) || (_isVolume(from) && _isVolume(to));
    final bool massVolume = d > 0 && ((_isMass(from) && _isVolume(to)) || (_isVolume(from) && _isMass(to)));
    final double factor = sameFamily || massVolume ? unitMgr.getConversionFactorForUnit(from, to, d) : 0;

    return Ingredient(
      bookIngredientId: ingredient.bookIngredientId,
      // 6 significant digits: 0.3, not 0.30000000000000004
      quantity: factor > 0 ? double.parse((quantity * factor).toStringAsPrecision(6)) : quantity,
      unitOverride: factor > 0 ? ingredient.unitOverride : from,
      densityOverride: ingredient.densityOverride,
      recipeId: ingredient.recipeId,
    );
  }
}
