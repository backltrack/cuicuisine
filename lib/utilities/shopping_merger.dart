import '../models/local_model.dart';
import '../models/shopping_model.dart';
import 'recipe_import_parser.dart';

/// Something to add to a shopping list (from a recipe or typed by hand).
class ShoppingCandidate {
  final String name;
  final double? quantity;
  final String unit;

  /// Ingredient density (0 = unknown), needed to convert mass ↔ volume.
  final double density;
  final String aisle;
  /// Recipes needing it: several when the same ingredient comes from several
  /// recipes added together (a menu).
  final List<ShoppingSource> sources;

  ShoppingCandidate({
    required this.name,
    required double? quantity,
    required this.unit,
    this.density = 0,
    required this.aisle,
    ShoppingSource? source,
    List<ShoppingSource>? sources,
  }) : quantity = quantity == 0 ? null : quantity,
       sources = sources ?? (source != null ? [source] : const []);

  /// [a] then the recipes of [b] not already in [a].
  static List<ShoppingSource> mergeSources(List<ShoppingSource> a, List<ShoppingSource> b) => [
        ...a,
        ...b.where((s) => !a.any((x) => x.recipeId == s.recipeId)),
      ];
}

enum MergeKind {
  /// no such ingredient in the list: new line
  add,

  /// same ingredient, same or convertible unit (g + kg): added to the line
  merge,

  /// same ingredient, mass vs volume with a known density: the user chooses
  ask,

  /// same ingredient, units that cannot be converted: separate line
  separate,
}

class MergePlan {
  final ShoppingCandidate candidate;
  final ShoppingItem? target;
  final MergeKind kind;

  /// candidate unit → target unit
  final double factor;

  /// for [MergeKind.ask]: true = convert and add to [target], false = separate line
  bool acceptMerge;

  MergePlan(this.candidate, this.target, this.kind, {this.factor = 1}) : acceptMerge = true;

  double? get convertedQuantity => candidate.quantity == null ? null : candidate.quantity! * factor;
}

/// Adds ingredients to a list, summing quantities when units allow it.
class ShoppingMerger {
  final Unit unitMgr;

  ShoppingMerger(this.unitMgr);

  bool _isMass(String u) => unitMgr.masses.unitList.contains(u);

  // current locale units only: the conversion table does not handle the other locale's aliases
  bool _isVolume(String u) => unitMgr.volumes.unitList.contains(u);

  static bool _sameUnit(String a, String b) => (a.isEmpty ? 'none' : a) == (b.isEmpty ? 'none' : b);

  /// Candidates with the same name and unit are grouped first (an ingredient
  /// used twice in a recipe), then each one is compared with the unchecked lines.
  List<MergePlan> plan(List<ShoppingCandidate> candidates, List<ShoppingItem> existing) {
    final List<ShoppingCandidate> grouped = [];
    for (final c in candidates) {
      final String n = RecipeImportParser.normalizeName(c.name);
      final int index = grouped.indexWhere(
        (g) => RecipeImportParser.normalizeName(g.name) == n && _sameUnit(g.unit, c.unit),
      );
      if (index < 0) {
        grouped.add(c);
        continue;
      }
      final g = grouped[index];
      grouped[index] = ShoppingCandidate(
        name: g.name,
        quantity: g.quantity == null && c.quantity == null ? null : (g.quantity ?? 0) + (c.quantity ?? 0),
        unit: g.unit,
        density: g.density != 0 ? g.density : c.density,
        aisle: g.aisle,
        // every recipe, not only the first one
        sources: ShoppingCandidate.mergeSources(g.sources, c.sources),
      );
    }

    return grouped.map((c) {
      final String n = RecipeImportParser.normalizeName(c.name);
      final targets = existing
          .where((i) => !i.checked && RecipeImportParser.normalizeName(i.name) == n)
          .toList();
      if (targets.isEmpty) return MergePlan(c, null, MergeKind.add);

      for (final t in targets) {
        if (_sameUnit(t.unit, c.unit)) return MergePlan(c, t, MergeKind.merge);
      }
      for (final t in targets) {
        if ((_isMass(t.unit) && _isMass(c.unit)) || (_isVolume(t.unit) && _isVolume(c.unit))) {
          return MergePlan(c, t, MergeKind.merge,
              factor: unitMgr.getConversionFactorForUnit(c.unit, t.unit, c.density));
        }
      }
      if (c.density > 0) {
        for (final t in targets) {
          if ((_isMass(t.unit) && _isVolume(c.unit)) || (_isVolume(t.unit) && _isMass(c.unit))) {
            return MergePlan(c, t, MergeKind.ask,
                factor: unitMgr.getConversionFactorForUnit(c.unit, t.unit, c.density));
          }
        }
      }
      return MergePlan(c, targets.first, MergeKind.separate);
    }).toList();
  }

  /// Items to upsert: updated copies of existing lines and new lines.
  List<ShoppingItem> apply(List<MergePlan> plans) {
    final Map<String, ShoppingItem> result = {};

    for (final p in plans) {
      final bool merge = p.target != null &&
          (p.kind == MergeKind.merge || (p.kind == MergeKind.ask && p.acceptMerge));
      final ShoppingCandidate c = p.candidate;

      if (merge) {
        final ShoppingItem item = result[p.target!.id] ??= p.target!.copy();
        final double? added = p.convertedQuantity;
        if (item.quantity != null || added != null) {
          item.quantity = (item.quantity ?? 0) + (added ?? 0);
        }
        for (final src in c.sources) {
          item.sources.add(ShoppingSource(
            recipeId: src.recipeId,
            recipeName: src.recipeName,
            // the added quantity belongs to one recipe only when there is one
            quantity: c.sources.length == 1 ? added : null,
          ));
        }
      } else {
        final item = ShoppingItem(
          name: c.name,
          quantity: c.quantity,
          unit: c.unit.isEmpty ? 'none' : c.unit,
          aisle: c.aisle,
          sources: c.sources.map((s) => s.copy()).toList(),
        );
        result[item.id] = item;
      }
    }
    return result.values.toList();
  }
}
