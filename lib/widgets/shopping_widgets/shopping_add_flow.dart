import 'package:flutter/material.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/data_model.dart';
import '../../models/local_model.dart';
import '../../models/shopping_model.dart';
import '../../utilities/aisle_resolver.dart';
import '../../utilities/shopping_merger.dart';
import '../../utilities/string_functions.dart';
import '../../utilities/toast_notifier.dart';

/// "1,5 kg", "3", "" (no quantity, no unit).
String formatShoppingQuantity(double? quantity, String unit, String locale) {
  final String u = unit == 'none' || unit.isEmpty ? '' : unit;
  if (quantity == null || quantity == 0) return u.isEmpty ? '' : u;
  String q = quantity == quantity.roundToDouble()
      ? quantity.toInt().toString()
      : quantity.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
  if (locale == 'fr') q = q.replaceAll('.', ',');
  return u.isEmpty ? q : '$q $u';
}

String shoppingListDisplayName(BuildContext context, ShoppingList list) =>
    list.personal ? S.of(context).shopping_personal_list : list.name;

/// Lists the current user can add items to, personal list first.
List<ShoppingList> writableShoppingLists() {
  final String? userId = DatabaseMgr().localMgr.getUserId();
  final lists = DatabaseMgr().localMgr.getShoppingLists().where((l) => l.canWrite(userId)).toList()
    ..sort((a, b) {
      if (a.personal != b.personal) return a.personal ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  return lists;
}

/// Merges [candidates] into [list] (asking the user about mass/volume conflicts)
/// and saves. Returns the number of saved lines, null when cancelled.
Future<int?> addCandidatesToShoppingList(
  BuildContext context,
  ShoppingList list,
  List<ShoppingCandidate> candidates,
) async {
  final String locale = LocaleMgr.getLocale(context);
  final merger = ShoppingMerger(Unit(locale));
  final plans = merger.plan(candidates, list.items);

  final conflicts = plans.where((p) => p.kind == MergeKind.ask).toList();
  if (conflicts.isNotEmpty) {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => _UnitConflictDialog(conflicts: conflicts, locale: locale),
    );
    if (ok != true) return null;
  }

  final items = merger.apply(plans);
  await DatabaseMgr().localMgr.upsertShoppingItems(list.id, items);
  return items.length;
}

/// Ingredients of a recipe as shopping candidates, quantities multiplied by [ratio].
/// [selected]: optional per-ingredient selection.
List<ShoppingCandidate> recipeShoppingCandidates(
  Recipe recipe,
  double ratio,
  AisleResolver aisles, {
  List<bool>? selected,
}) {
  final source = ShoppingSource(recipeId: recipe.id, recipeName: recipe.name);
  final candidates = <ShoppingCandidate>[];
  for (int i = 0; i < recipe.recipeIngredients.length; i++) {
    if (selected != null && !selected[i]) continue;
    final Ingredient ing = recipe.recipeIngredients[i];
    final String name = ing.getName();
    if (name.isEmpty) continue;
    candidates.add(ShoppingCandidate(
      name: name,
      quantity: ing.quantity != null ? ing.quantity! * ratio : null,
      unit: ing.getUnit().isEmpty ? 'none' : ing.getUnit(),
      density: ing.getDensity(),
      aisle: aisles.aisleFor(name),
      source: source,
    ));
  }
  return candidates;
}

// ── Add from a recipe ────────────────────────────────────────────────

Future<void> showAddToShoppingListSheet(BuildContext context, Recipe recipe) async {
  final lists = writableShoppingLists();
  if (lists.isEmpty) {
    ToastNotifier().showWarning(S.of(context).shopping_no_writable_list);
    return;
  }
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).cardColor,
    builder: (_) => _AddRecipeSheet(recipe: recipe, lists: lists),
  );
}

class _AddRecipeSheet extends StatefulWidget {
  final Recipe recipe;
  final List<ShoppingList> lists;

  const _AddRecipeSheet({required this.recipe, required this.lists});

  @override
  State<_AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<_AddRecipeSheet> {
  late ShoppingList _list = widget.lists.first;
  late int _servings = widget.recipe.quantity > 0 ? widget.recipe.quantity : 1;
  late final List<bool> _selected = List.filled(widget.recipe.recipeIngredients.length, true);
  bool _saving = false;

  double get _ratio => widget.recipe.quantity > 0 ? _servings / widget.recipe.quantity : 1;

  Future<void> _add() async {
    setState(() => _saving = true);
    final candidates = recipeShoppingCandidates(
      widget.recipe,
      _ratio,
      AisleResolver.current(LocaleMgr.getLocale(context)),
      selected: _selected,
    );
    final String listName = shoppingListDisplayName(context, _list);
    final s = S.of(context);
    final int? count = await addCandidatesToShoppingList(context, _list, candidates);
    if (!mounted) return;
    setState(() => _saving = false);
    if (count == null) return;
    Navigator.pop(context);
    ToastNotifier().showSuccess(s.shopping_added(count, listName));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final String locale = LocaleMgr.getLocale(context);
    final int count = _selected.where((v) => v).length;
    final ingredients = widget.recipe.recipeIngredients;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(s.shopping_add_to_list, style: theme.textTheme.titleMedium),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(widget.recipe.name, style: theme.textTheme.bodyMedium),
            ),
            // target list
            if (widget.lists.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonFormField<ShoppingList>(
                  initialValue: _list,
                  decoration: InputDecoration(isDense: true, labelText: s.shopping_title),
                  dropdownColor: theme.cardColor,
                  items: widget.lists
                      .map((l) => DropdownMenuItem(
                            value: l,
                            child: Text(shoppingListDisplayName(context, l), style: textStyle),
                          ))
                      .toList(),
                  onChanged: (l) => setState(() => _list = l ?? _list),
                ),
              ),
            // servings
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Text(s.shopping_servings, style: textStyle),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: _servings > 1 ? () => setState(() => _servings--) : null,
                  ),
                  Text('$_servings', style: theme.textTheme.titleMedium),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => setState(() => _servings++),
                  ),
                  Expanded(child: Text(widget.recipe.quantityType, style: textStyle, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: ingredients.length,
                itemBuilder: (_, i) {
                  final ing = ingredients[i];
                  return CheckboxListTile(
                    dense: true,
                    value: _selected[i],
                    onChanged: (v) => setState(() => _selected[i] = v ?? false),
                    title: Text(beautifyName(ing.getName()), style: textStyle),
                    secondary: Text(
                      formatShoppingQuantity(ing.quantity != null ? ing.quantity! * _ratio : null, ing.getUnit(), locale),
                      style: textStyle,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: count == 0 || _saving ? null : _add,
                child: Text(s.shopping_add_to_list_button(count)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Mass / volume conflicts ──────────────────────────────────────────

class _UnitConflictDialog extends StatefulWidget {
  final List<MergePlan> conflicts;
  final String locale;

  const _UnitConflictDialog({required this.conflicts, required this.locale});

  @override
  State<_UnitConflictDialog> createState() => _UnitConflictDialogState();
}

class _UnitConflictDialogState extends State<_UnitConflictDialog> {
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;

    return AlertDialog(
      title: Text(s.shopping_unit_conflict_title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.shopping_unit_conflict_description, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              for (final p in widget.conflicts) ...[
                Text(
                  "${beautifyName(p.candidate.name)} : "
                  "${formatShoppingQuantity(p.candidate.quantity, p.candidate.unit, widget.locale)}",
                  style: textStyle.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  s.shopping_unit_conflict_existing(
                    formatShoppingQuantity(p.target!.quantity, p.target!.unit, widget.locale),
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: true,
                      label: Text(s.shopping_unit_conflict_merge(formatShoppingQuantity(
                        (p.target!.quantity ?? 0) + (p.convertedQuantity ?? 0),
                        p.target!.unit,
                        widget.locale,
                      ))),
                    ),
                    ButtonSegment(value: false, label: Text(s.shopping_unit_conflict_separate)),
                  ],
                  selected: {p.acceptMerge},
                  onSelectionChanged: (v) => setState(() => p.acceptMerge = v.first),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
        ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(s.ok)),
      ],
    );
  }
}
