import 'package:cuicuisine/utilities/string_functions.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../models/data_model.dart';
import '../../models/local_model.dart';
import '../../generated/l10n.dart';
import '../../utilities/recipe_links.dart';
import '../../themes/theme_mgr.dart';

class IngredientTile extends StatefulWidget {
  final Ingredient ingredient;
  final String locale;
  final double quantityRatio;
  /// Recipe showing this ingredient (to ask access to a linked recipe).
  final String? recipeId;

  const IngredientTile({
    super.key,
    required this.ingredient,
    required this.locale,
    this.quantityRatio = 1.0,
    this.recipeId,
  });

  @override
  _IngredientTileState createState() => _IngredientTileState();
}

class _IngredientTileState extends State<IngredientTile> {
  Ingredient get ingredient => widget.ingredient;
  late Unit unitMgr;
  late String baseUnit;
  late String currentUnit;

  @override
  void initState() {
    super.initState();
    baseUnit = ingredient.getUnit();
    currentUnit = baseUnit;
    unitMgr = Unit(widget.locale);
  }

  @override
  void didUpdateWidget(covariant IngredientTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // the recipe was edited: this tile may now show another ingredient
    final String unit = ingredient.getUnit();
    if (oldWidget.ingredient != widget.ingredient || unit != baseUnit) {
      baseUnit = unit;
      currentUnit = unit;
    }
  }

  String parseQuantity(double quantity) {
    if (quantity.round().toDouble() == quantity) {
      return quantity.round().toString();
    } else if ((quantity * 10).round().toDouble() == quantity * 10) {
      return quantity.toStringAsFixed(1);
    } else if ((quantity * 100).round().toDouble() == quantity * 100) {
      return quantity.toStringAsFixed(2);
    } else {
      return quantity.toStringAsFixed(3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double density = ingredient.getDensity();
    double unitFactor = unitMgr.getConversionFactorForUnit(
      baseUnit,
      currentUnit,
      density,
    );
    double quantity =
        (ingredient.quantity ?? 0.0) * widget.quantityRatio * unitFactor;

    List<String> compatibleUnits = unitMgr.getCompatibleUnitsForUnit(
      baseUnit,
      density,
    );

    final theme = ThemeMgr.getTheme(context)!;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(4),
      ),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.only(left: 12),
      height: 45,
      child: Row(
        children: [
          SizedBox(
            width: 80.0,
            child: parseQuantity(quantity) == '0'
                ? const SizedBox()
                : Text(
                    [
                      parseQuantity(quantity),
                      if (baseUnit != "none" && baseUnit != "quantity")
                        currentUnit,
                    ].join(" "),
                    style: theme.textTheme.bodyLarge,
                  ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                beautifyName(ingredient.getName()),
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          // linked recipe ("pâte brisée" → its recipe): one tap to open it
          if (ingredient.recipeId != null && widget.recipeId != null)
            IconButton(
              tooltip: S.of(context).ingredient_open_recipe,
              icon: FaIcon(
                RecipeLinks.linkedRecipe(ingredient) != null ? FontAwesomeIcons.bookOpen : FontAwesomeIcons.lock,
                size: 18,
              ),
              onPressed: () => RecipeLinks.open(context, ingredient, fromRecipeId: widget.recipeId!),
            ),
          // keeps the link buttons aligned with those of rows that have a unit button
          if (ingredient.recipeId != null && widget.recipeId != null && compatibleUnits.length <= 1)
            const SizedBox(width: 48),
          // unit button last: aligned from one row to the next
          if (compatibleUnits.length > 1)
            PopupMenuButton(
              icon: const FaIcon(FontAwesomeIcons.scaleBalanced, size: 20),
              itemBuilder: (ctx) => List<PopupMenuItem>.generate(
                compatibleUnits.length,
                (unitIndex) => PopupMenuItem(
                  child: Text(
                    compatibleUnits[unitIndex],
                    style: theme.textTheme.bodyLarge,
                  ),
                  onTap: () {
                    setState(() {
                      currentUnit = compatibleUnits[unitIndex];
                    });
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
