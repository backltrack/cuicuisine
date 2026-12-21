import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../themes/colors.dart';
import '../../utilities/recipe_import_parser.dart';
import '../../utilities/string_functions.dart';
import '../../widgets/recipe_widgets/book_picker_popup.dart';
import '../../widgets/core_widgets/neutral_style.dart';
import '../../widgets/recipe_widgets/ingredient_picker_sheet.dart';

/// Copies [recipe] into another book: picks the destination book, then (when
/// it is another book) maps each ingredient to the destination book's
/// ingredients, as the web import does. Returns true once copied.
Future<bool> copyRecipeToBook(BuildContext context, Recipe recipe) async {
  final localMgr = DatabaseMgr().localMgr;
  final String? bookId = await showBookPickerDialog(context: context, books: localMgr.getUserBooks(getWritableOnly: true));
  if (bookId == null || !context.mounted) return false;
  final Book? source = localMgr.findBookForRecipe(recipe.id);
  // same book: its ingredients are already the right ones
  if (source == null || source.id == bookId || recipe.recipeIngredients.isEmpty) {
    await localMgr.duplicateRecipe(recipe, bookId);
    return true;
  }
  final bool? copied = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => RecipeCopyPage(recipe: recipe, destinationBookId: bookId)),
  );
  return copied == true;
}

/// One ingredient of the copied recipe and its ingredient in the destination book.
class _CopyLine {
  final Ingredient ingredient;
  /// in the source book (null: unknown on this device)
  final BookIngredient? source;
  IngredientResolution resolution;
  BookIngredient? match;
  String createName;

  _CopyLine(this.ingredient, this.source, List<BookIngredient> destination)
    : match = source == null ? null : RecipeImportParser.exactMatch(source.name, destination),
      resolution = IngredientResolution.unresolved,
      createName = source?.name ?? '' {
    // same name in the destination book: that one; else a copy of the source
    // ingredient (shown, and changeable, before copying)
    resolution = match != null
        ? IngredientResolution.matched
        : source != null
            ? IngredientResolution.create
            : IngredientResolution.unresolved;
  }
}

class RecipeCopyPage extends StatefulWidget {
  final Recipe recipe;
  final String destinationBookId;

  const RecipeCopyPage({super.key, required this.recipe, required this.destinationBookId});

  @override
  State<RecipeCopyPage> createState() => _RecipeCopyPageState();
}

class _RecipeCopyPageState extends State<RecipeCopyPage> {
  late final Book? _destination = DatabaseMgr().localMgr.getBook(widget.destinationBookId);
  late final List<BookIngredient> _destinationIngredients = [...?_destination?.bookIngredients];
  late final List<_CopyLine> _lines = [
    for (final ing in widget.recipe.recipeIngredients)
      _CopyLine(ing, DatabaseMgr().localMgr.getBookIngredient(ing.bookIngredientId), _destinationIngredients),
  ];
  bool _saving = false;

  int get _unresolvedCount => _lines.where((l) => l.resolution == IngredientResolution.unresolved).length;

  Future<void> _resolve(_CopyLine line) async {
    final result = await showIngredientPicker(
      context,
      initialSearch: line.source?.name ?? '',
      bookIngredients: _destinationIngredients,
    );
    if (result == null) return;
    setState(() {
      line.resolution = result.$1;
      line.match = result.$2;
      if (result.$1 == IngredientResolution.create) line.createName = result.$3;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final localMgr = DatabaseMgr().localMgr;
    // ingredients created by this copy, by normalized name (no duplicates)
    final Map<String, BookIngredient> created = {};
    final List<Ingredient> ingredients = [];
    // new index of each kept ingredient (ignored lines shift the categories)
    final List<int> keptBefore = [];
    for (final line in _lines) {
      keptBefore.add(ingredients.length);
      final Ingredient ing = line.ingredient;
      // what the recipe really uses (its own unit / density, or the source ingredient's)
      final String unit = ing.getUnit();
      final double density = ing.getDensity();
      switch (line.resolution) {
        case IngredientResolution.matched:
          final BookIngredient bi = line.match!;
          ingredients.add(Ingredient(
            bookIngredientId: bi.id,
            quantity: ing.quantity,
            unitOverride: unit.isEmpty || unit == bi.unit ? null : unit,
            densityOverride: density == 0 || density == bi.density ? null : density,
            recipeId: ing.recipeId,
          ));
        case IngredientResolution.create:
          final String name = line.createName.trim();
          final BookIngredient bi = created[RecipeImportParser.normalizeName(name)] ??= await localMgr.addBookIngredient(
            widget.destinationBookId,
            name,
            line.source?.unit ?? (unit.isEmpty ? 'none' : unit),
            line.source?.density ?? density,
          );
          ingredients.add(Ingredient(
            bookIngredientId: bi.id,
            quantity: ing.quantity,
            unitOverride: unit.isEmpty || unit == bi.unit ? null : unit,
            densityOverride: density == 0 || density == bi.density ? null : density,
            recipeId: ing.recipeId,
          ));
        case IngredientResolution.ignored:
        case IngredientResolution.unresolved:
          break;
      }
    }
    keptBefore.add(ingredients.length);
    final sections = [
      for (final s in widget.recipe.ingredientSections)
        IngredientSection(name: s.name, start: keptBefore[s.start.clamp(0, keptBefore.length - 1)]),
    ];
    await localMgr.duplicateRecipe(widget.recipe, widget.destinationBookId,
        ingredients: ingredients, ingredientSections: sections);
    if (mounted) Navigator.pop(context, true);
  }

  String _quantityText(Ingredient ing) {
    final double q = ing.quantity ?? 0;
    final String unit = ing.getUnit();
    if (q == 0) return '';
    final String n = q == q.roundToDouble() ? q.toInt().toString() : q.toString();
    return unit == 'none' || unit == 'quantity' || unit.isEmpty ? n : '$n $unit';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final int remaining = _unresolvedCount;

    return Scaffold(
      appBar: AppBar(title: Text(s.copy_title(_destination?.name ?? ''))),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(
            onPressed: remaining > 0 || _saving ? null : _save,
            child: _saving
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(remaining > 0 ? s.import_remaining(remaining) : s.copy_save),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.recipe.name, style: theme.textTheme.displayMedium),
          const SizedBox(height: 4),
          Text(s.copy_intro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          for (final line in _lines) _lineCard(context, line, textStyle),
        ],
      ),
    );
  }

  Widget _lineCard(BuildContext context, _CopyLine line, TextStyle textStyle) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final (IconData icon, Color color, String label) = switch (line.resolution) {
      IngredientResolution.matched => (FontAwesomeIcons.circleCheck, StatusColors.success, beautifyName(line.match!.name)),
      IngredientResolution.create => (FontAwesomeIcons.circlePlus, theme.colorScheme.primary, s.import_line_new(line.createName)),
      IngredientResolution.ignored => (FontAwesomeIcons.circleMinus, theme.disabledColor, s.import_line_ignored),
      IngredientResolution.unresolved => (FontAwesomeIcons.circleExclamation, theme.colorScheme.error, s.import_line_unresolved),
    };
    final String original = [
      _quantityText(line.ingredient),
      line.source != null ? beautifyName(line.source!.name) : s.copy_unknown_ingredient,
    ].where((v) => v.isNotEmpty).join(' · ');

    return NeutralCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _resolve(line),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // as in the source recipe
              Text(original, style: theme.textTheme.bodyMedium!.copyWith(fontStyle: FontStyle.italic)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(label, style: textStyle, overflow: TextOverflow.ellipsis)),
                  FaIcon(FontAwesomeIcons.penToSquare, size: 16, color: textStyle.color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
