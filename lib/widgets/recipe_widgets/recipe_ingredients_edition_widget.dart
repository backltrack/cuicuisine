import 'package:cuicuisine/l10n/locale_mgr.dart';
import 'package:cuicuisine/themes/theme_mgr.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../utilities/string_functions.dart';
import '../../widgets/recipe_widgets/quantity_widget.dart';

import 'ingredient_edition_tile_widget.dart';
import '../core_widgets/my_outlined_button.dart';

/// Ingredients of a recipe in edition, with their categories: [items] holds
/// Ingredient and IngredientSection (category title) in display order, moved
/// together with the drag handles. The callbacks get an index in [items].
class RecipeIngredientsEditionWidget extends StatefulWidget {
  final List<Object> items;
  final int defaultQuantity;
  final String quantityType;
  final Function(int) onEdit;
  final Function(int) onRemove;
  final Function() onAddIngredient;
  final Function() onAddSection;
  final Function(int) onNumberChanged;
  final Function(String) onQuantityTypeChanged;

  const RecipeIngredientsEditionWidget({
    super.key,
    required this.items,
    required this.defaultQuantity,
    required this.quantityType,
    required this.onEdit,
    required this.onRemove,
    required this.onAddIngredient,
    required this.onAddSection,
    required this.onNumberChanged,
    required this.onQuantityTypeChanged
  });

  @override
  _RecipeIngredientsEditionWidgetState createState() => _RecipeIngredientsEditionWidgetState();
}

class _RecipeIngredientsEditionWidgetState extends State<RecipeIngredientsEditionWidget> {
  int _quantity = 1;
  String _quantityType = "";
  List<Object> _items = [];
  late String locale;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _quantity = widget.defaultQuantity;
    _quantityType = widget.quantityType;
    _items = widget.items;
    locale = LocaleMgr.getLocale(context);
  }

  Widget _dragHandle(BuildContext context, int index) => ReorderableDragStartListener(
        index: index,
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: FaIcon(FontAwesomeIcons.gripVertical, size: 16,
                color: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color!.withValues(alpha: .6)),
          ),
        ),
      );

  /// Title row of a category: moved like an ingredient, renamed or removed
  /// (its ingredients stay, in the category above).
  Widget _sectionTile(BuildContext context, IngredientSection section, int index) {
    final theme = ThemeMgr.getTheme(context)!;
    final Color iconColor = theme.textTheme.bodyLarge!.color!;
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 4),
      height: 45,
      child: Row(
        children: [
          _dragHandle(context, index),
          FaIcon(FontAwesomeIcons.layerGroup, size: 14, color: iconColor.withValues(alpha: .7)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(section.name, style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis),
          ),
          IconButton(
            tooltip: S.of(context).ingredient_section_rename,
            icon: FaIcon(FontAwesomeIcons.pen, color: iconColor),
            onPressed: () => widget.onEdit(index),
          ),
          IconButton(
            tooltip: S.of(context).ingredient_section_remove,
            icon: FaIcon(FontAwesomeIcons.solidTrashCan, color: iconColor),
            onPressed: () => widget.onRemove(index),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: ThemeMgr.getTheme(context)!.cardColor,
          borderRadius: BorderRadius.circular(12)
      ),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(left: 8, top: 8, right: 8),
      child: Column(
        children: [
          Text(
            S.of(context).ingredient_widget_title,
            style: ThemeMgr.getTheme(context)!.textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          QuantityEditorWidget(
            quantity: _quantity,
            quantityType: _quantityType,
            isEdition: true,
            onQuantityChanged: (int value) {
              widget.onNumberChanged(value);
              _quantity = value;
            },
            onTypeChanged: (String value) {
              widget.onQuantityTypeChanged(value);
              _quantityType = value;
            },
          ),
          const SizedBox(height: 12),
          ReorderableListView(
            // our own handle at the start of the row: the default one (desktop)
            // is drawn over the remove button
            buildDefaultDragHandles: false,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: List<Widget>.generate(_items.length, (index) {
              final Object item = _items[index];
              // long press anywhere on the row also moves it (touch screens)
              return ReorderableDelayedDragStartListener(
                key: ObjectKey(item),
                index: index,
                child: item is IngredientSection
                    ? _sectionTile(context, item, index)
                    : IngredientEditionTile(
                        ingredient: item as Ingredient,
                        locale: locale,
                        dragHandle: _dragHandle(context, index),
                        onEdit: () { widget.onEdit(index); },
                        onRemove: () { widget.onRemove(index); },
                      ),
              );
            }),
            onReorder: (int oldIndex, int newIndex) {
              if (newIndex > oldIndex) newIndex--;
              _items = moveListItem(_items, oldIndex, newIndex) as List<Object>;
              setState(() {});
            },
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              MyOutlinedButton(
                text: S.of(context).add_button,
                icon: FontAwesomeIcons.plus,
                onPressed: widget.onAddIngredient,
              ),
              // a category ("Sauce", "Pâte"...) for the ingredients placed under it
              MyOutlinedButton(
                text: S.of(context).ingredient_section_add,
                icon: FontAwesomeIcons.layerGroup,
                onPressed: widget.onAddSection,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
