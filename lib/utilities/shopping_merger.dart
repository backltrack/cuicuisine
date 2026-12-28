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

  /// Same unit whatever the case ("ml" = "mL") and the language of the
  /// spoon units ("tsp" = "cac"): the current locale's spelling. Free units
  /// ("sachet") are kept as typed; no unit → 'none'.
  String canonicalUnit(String unit) {
    final String u = unit.trim();
    if (u.isEmpty || u == 'none') return 'none';
    final String lower = u.toLowerCase();
    for (final m in unitMgr.masses.unitList) {
      if (m.toLowerCase() == lower) return m;
    }
    final v = unitMgr.volumes;
    for (final e in v.aliases.entries) {
      if (e.key.toLowerCase() == lower) {
        return switch (e.value) {
          'tsp' => v.tsp,
          'Tbs' => v.tbs,
          'cup' => v.cup,
          'mL' => v.mL,
          'cL' => v.cL,
          _ => v.L,
        };
      }
    }
    return u;
  }

  bool _isMass(String u) => unitMgr.masses.unitList.contains(canonicalUnit(u));

  bool _isVolume(String u) => unitMgr.volumes.unitList.contains(canonicalUnit(u));

  bool _sameUnit(String a, String b) => canonicalUnit(a) == canonicalUnit(b);

  /// Both masses or both volumes (no density needed).
  bool _sameFamily(String a, String b) => (_isMass(a) && _isMass(b)) || (_isVolume(a) && _isVolume(b));

  /// [fromUnit] → [toUnit], both canonicalized.
  double _factor(String fromUnit, String toUnit, double density) =>
      unitMgr.getConversionFactorForUnit(canonicalUnit(fromUnit), canonicalUnit(toUnit), density);

  /// Candidates with the same name and the same or a convertible unit are
  /// grouped first (an ingredient used twice in a recipe, or by several
  /// recipes of a menu: 20 cL + 100 mL), in the unit of the first one; then
  /// each group is compared with the unchecked lines.
  List<MergePlan> plan(List<ShoppingCandidate> candidates, List<ShoppingItem> existing) {
    final List<ShoppingCandidate> grouped = [];
    for (final c in candidates) {
      final String n = RecipeImportParser.normalizeName(c.name);
      int index = grouped.indexWhere(
        (g) => RecipeImportParser.normalizeName(g.name) == n && _sameUnit(g.unit, c.unit),
      );
      if (index < 0) {
        index = grouped.indexWhere(
          (g) => RecipeImportParser.normalizeName(g.name) == n && _sameFamily(g.unit, c.unit),
        );
      }
      if (index < 0) {
        grouped.add(c);
        continue;
      }
      final g = grouped[index];
      final double factor = _sameUnit(g.unit, c.unit) ? 1 : _factor(c.unit, g.unit, c.density);
      final double? total =
          g.quantity == null && c.quantity == null ? null : (g.quantity ?? 0) + (c.quantity ?? 0) * factor;
      // the unit of the biggest part: 2 cac + 50 cL → 51 cL, not 102 cac
      final bool useC = factor != 1 && factor > 0 && (c.quantity ?? 0) * factor > (g.quantity ?? 0);
      grouped[index] = ShoppingCandidate(
        name: g.name,
        quantity: total == null ? null : (useC ? total / factor : total),
        unit: useC ? c.unit : g.unit,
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
        if (_sameFamily(t.unit, c.unit)) {
          return MergePlan(c, t, MergeKind.merge, factor: _factor(c.unit, t.unit, c.density));
        }
      }
      if (c.density > 0) {
        for (final t in targets) {
          if ((_isMass(t.unit) && _isVolume(c.unit)) || (_isVolume(t.unit) && _isMass(c.unit))) {
            return MergePlan(c, t, MergeKind.ask, factor: _factor(c.unit, t.unit, c.density));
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
          unit: canonicalUnit(c.unit),
          aisle: c.aisle,
          sources: c.sources.map((s) => s.copy()).toList(),
        );
        result[item.id] = item;
      }
    }
    return result.values.toList();
  }
}
