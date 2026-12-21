import 'dart:math';

import 'package:cuicuisine/l10n/locale_mgr.dart';
import 'package:flutter/material.dart';
import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../widgets/core_widgets/section_card.dart';
import '../../widgets/recipe_widgets/ingredient_tile_widget.dart';
import '../../widgets/recipe_widgets/quantity_widget.dart';
import '../../utilities/logger.dart';

final _log = Logger('RecipeIngredientsWidget');


class RecipeIngredientsWidget extends StatefulWidget {
  final List<Ingredient> ingredients;
  final int defaultQuantity;
  final String quantityType;
  final VoidCallback? onEdit;
  /// Recipe of these ingredients (links to other recipes).
  final String? recipeId;
  /// Categories of the ingredients ("Sauce", "Pâte"...).
  final List<IngredientSection> sections;

  const RecipeIngredientsWidget({super.key, required this.ingredients, required this.quantityType, required this.defaultQuantity, this.onEdit, this.recipeId, this.sections = const []});

  @override
  _RecipeIngredientsWidgetState createState() => _RecipeIngredientsWidgetState();
}

class _RecipeIngredientsWidgetState extends State<RecipeIngredientsWidget> {

  int _quantity = 1;
  double _multiplier = 1;

  bool _isListViewOpened = false;

  final int _maxIngredientDisplay = 6;

  String? locale;

  // List<String> currentUnits = [];

  @override
  void initState() {
    super.initState();
    _quantity = widget.defaultQuantity;
    locale = LocaleMgr.getLocale(context);
  }
  @override
  void dispose() {
    super.dispose();
    // Dispose of any resources if needed
    _log.fine('dispose recipe ingredients widget ${widget.key}');
  }
  
  String parseQuantity(double quantity) {
    if (quantity.round().toDouble() == quantity) {
      return quantity.round().toString();
    } 
    else if ((quantity * 10).round().toDouble() == quantity * 10) {
      return quantity.toStringAsFixed(1);
    }
    else if ((quantity * 100).round().toDouble() == quantity * 100) {
      return quantity.toStringAsFixed(2);
    }
    else {
      return quantity.toStringAsFixed(3);
    }
  }

  /// Category titles and ingredient tiles; folded: the first ingredients only.
  List<Widget> _ingredientRows(BuildContext context) {
    final theme = Theme.of(context);
    final int shown = _isListViewOpened ? widget.ingredients.length : min(_maxIngredientDisplay, widget.ingredients.length);
    final double quantityRatio = _quantity * _multiplier / widget.defaultQuantity.toDouble();
    final rows = <Widget>[];
    for (final (name, indexes) in IngredientSection.group(widget.sections, widget.ingredients.length)) {
      final visible = indexes.where((i) => i < shown).toList();
      // folded list: no title for a category whose ingredients are hidden
      if (visible.isEmpty && indexes.isNotEmpty) continue;
      if (name != null && (visible.isNotEmpty || _isListViewOpened || indexes.isEmpty && shown == widget.ingredients.length)) {
        rows.add(Padding(
          padding: EdgeInsets.fromLTRB(4, rows.isEmpty ? 0 : 12, 4, 4),
          child: Text(name, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
        ));
      }
      for (final i in visible) {
        rows.add(IngredientTile(
          ingredient: widget.ingredients[i],
          locale: locale!,
          quantityRatio: quantityRatio,
          recipeId: widget.recipeId,
        ));
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    _log.fine("build: qty=$_quantity type=${widget.quantityType}");

    return locale == null ? const Center(child: CircularProgressIndicator()) :
    SectionCard(
      title: S.of(context).ingredient_widget_title,
      icon: FontAwesomeIcons.basketShopping,
      onEdit: widget.onEdit,
      child: Column(
        children: [
          // persons selector
          QuantityEditorWidget(
            quantity: _quantity,
            multiplier: _multiplier,
            quantityType: widget.quantityType,
            onQuantityChanged: (int value) {
              setState(() {
                _quantity = value;
              });
            },
            onMultiplierChanged: (double value) {
              setState(() {
                _multiplier = value;
              });
            },
          ),

          const SizedBox(height: 12),
          //Ingredient Viewer, by category
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _ingredientRows(context),
          ),
          // Expand button
          if (widget.ingredients.length > _maxIngredientDisplay) IconButton(
            onPressed: () {
              setState(() {
                _isListViewOpened = !_isListViewOpened;
              });
            },
            icon: _isListViewOpened ? const Icon(Icons.keyboard_arrow_up_rounded) : const Icon(Icons.keyboard_arrow_down_rounded)
          )
        ],
      ),
    );
  }
}
