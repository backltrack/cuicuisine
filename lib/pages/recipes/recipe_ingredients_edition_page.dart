import 'package:cuicuisine/models/update_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../generated/l10n.dart';
import '../../database/database_mgr.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/data_model.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/core_widgets/my_text_field.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../widgets/recipe_widgets/recipe_ingredients_edition_widget.dart';
import '../../utilities/logger.dart';

final _log = Logger('RecipeIngredientsEditionPage');

class RecipeIngredientsEditionPage extends StatefulWidget {
  const RecipeIngredientsEditionPage({super.key});

  @override
  _RecipeIngredientsEditionPageState createState() =>
      _RecipeIngredientsEditionPageState();
}

class _RecipeIngredientsEditionPageState
    extends State<RecipeIngredientsEditionPage> {
  /// Ingredients and category titles (IngredientSection), in display order.
  List<Object> items = [];
  int quantity = 2;
  String quantityType = "";

  String? locale;

  bool shouldInit = true;

  @override
  void initState() {
    super.initState();

    locale = LocaleMgr.getLocale(context);
    setState(() {});
  }

  /// Name of a category ("Sauce", "Pâte", "Glaçage"...); null when cancelled or empty.
  Future<String?> _askSectionName({String initial = ''}) async {
    final controller = TextEditingController(text: initial);
    final bool? ok = await showAlertDialog(
      context: context,
      title: S.of(context).ingredient_section_title,
      action: S.of(context).common_save,
      description: MyTextField(
        textEditingController: controller,
        label: S.of(context).ingredient_section_name,
        icon: FontAwesomeIcons.layerGroup,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
      ),
    );
    final String name = controller.text.trim();
    controller.dispose();
    return ok == true && name.isNotEmpty ? name : null;
  }

  @override
  Widget build(BuildContext context) {
    // load params
    final routeArgs =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    final String recipeId = routeArgs['id']!;
    final List<Ingredient> currentRecipeIngredients = routeArgs['ingredients']!;
    final List<IngredientSection> currentSections = routeArgs['sections'] as List<IngredientSection>? ?? const [];
    final int currentQuantity = routeArgs['quantity']!;
    final String currentQuantityType = routeArgs['quantityType']!;

    if (shouldInit) {
      items = IngredientSection.interleave(currentRecipeIngredients, currentSections);

      quantity = currentQuantity;
      quantityType = currentQuantityType;

      shouldInit = false;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).recipe_edition_ingredients_title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            bool returnValue = false;
            await showAlertDialog(
              destructive: true,
              context: context,
              title: S.of(context).popup_loose_data_title,
              action: S.of(context).popup_quit_title,
              description: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    S.of(context).popup_loose_data_1,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    S.of(context).recipe_edition_update,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    S.of(context).popup_loose_data_2,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    S.of(context).popup_loose_data_3,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ).then((value) {
              _log.fine("ingredients updated: $value");
              if (value != null && value) {
                returnValue = true;
              }
            });

            SchedulerBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pop(returnValue);
            });
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            RecipeIngredientsEditionWidget(
              key: UniqueKey(),
              items: items,
              defaultQuantity: quantity,
              quantityType: quantityType,
              onNumberChanged: (int value) {
                setState(() {
                  quantity = value;
                });
              },
              onQuantityTypeChanged: (String value) {
                setState(() {
                  quantityType = value;
                });
              },
              onRemove: (int index) {
                items.removeAt(index);
                setState(() {});
              },
              onAddSection: () async {
                final String? name = await _askSectionName();
                if (name != null) setState(() => items.add(IngredientSection(name: name, start: 0)));
              },
              onEdit: (int index) async {
                final Object item = items[index];
                if (item is IngredientSection) {
                  final String? name = await _askSectionName(initial: item.name);
                  if (name != null) setState(() => item.name = name);
                  return;
                }
                final Ingredient ingredient = item as Ingredient;
                final result = await Navigator.pushNamed(
                  context,
                  '${ModalRoute.of(context)!.settings.name!}/edition',
                  arguments: {
                    'isNew': false,
                    'locale': locale,
                    // a copy: "back" must not keep a half-edited ingredient
                    'ingredient': ingredient.copy(),
                    'recipeId': recipeId,
                  },
                );
                if (result != null && result is Ingredient) {
                  ingredient.bookIngredientId = result.bookIngredientId;
                  ingredient.unitOverride = result.unitOverride;
                  ingredient.quantity = result.quantity;
                  ingredient.densityOverride = result.densityOverride;
                  ingredient.recipeId = result.recipeId;
                  setState(() {});
                }
              },
              onAddIngredient: () async {
                var result = await Navigator.pushNamed(
                  context,
                  '${ModalRoute.of(context)!.settings.name!}/edition',
                  arguments: {'isNew': true, 'locale': locale, 'recipeId': recipeId},
                );
                if (result != null && result is Ingredient) {
                  items.add(result);
                  setState(() {});
                }
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: Text(S.of(context).recipe_edition_update),
        onPressed: () {
          // categories saved as positions: the ingredients are not changed
          final (ingredients, sections) = IngredientSection.split(items);
          DatabaseMgr().localMgr.updateRecipe(
            recipeId,
            RecipeUpdate(
              id: recipeId,
              quantity: quantity,
              quantityType: quantityType,
              recipeIngredients: ingredients,
              ingredientSections: sections,
            ),
          );

          Navigator.pop(context, 'update');
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
