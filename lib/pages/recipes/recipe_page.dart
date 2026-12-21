import 'dart:io';

import 'package:cuicuisine/database/database_mgr.dart';
import 'package:cuicuisine/models/update_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../pages/404.dart';
import '../../themes/theme_mgr.dart';
import '../../utilities/import_export.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/recipe_widgets/image_popup.dart';
import '../../widgets/recipe_widgets/image_slideshow.dart';
import '../../widgets/recipe_widgets/recipe_popup_menu.dart';
import '../../widgets/shopping_widgets/shopping_add_flow.dart';
import '../../widgets/recipe_widgets/book_picker_popup.dart';
import '../../widgets/recipe_widgets/recipe_comments_widget.dart';
import '../../widgets/core_widgets/section_card.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/recipe_widgets/recipe_ingredients_widget.dart';
import '../../widgets/recipe_widgets/recipe_steps_widget.dart';
import '../../widgets/recipe_widgets/recipe_tags_widget.dart';
import '../../widgets/recipe_widgets/recipe_time_widget.dart';
import 'recipe_name_page.dart';
import '../../themes/colors.dart';
import '../../widgets/cellar_widgets/wine_tile.dart';
import '../../utilities/wine_pairing.dart';

class RecipePage extends StatefulWidget {
  static const route = "/home/recipe";

  const RecipePage({super.key});

  @override
  _RecipePageState createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  bool isEditMode = false;
  bool canOpenImagePopup = kIsWeb || !(Platform.isAndroid || Platform.isIOS);

  // Modal Rout args not loaded yet
  bool shouldInit = true;

  late Recipe recipe;
  late bool isNewRecipe;

  late String _currentBookId;

  late Book currentBook;

  AccessLevel userAccess = AccessLevel.read;

  String updateRecipes = "";

  @override
  void initState() {
    super.initState();

    _currentBookId = DatabaseMgr().localMgr.getCurrentBookId()!;
    currentBook = DatabaseMgr().localMgr.getBook(_currentBookId)!;
    userAccess =
        currentBook.access[DatabaseMgr().localMgr.getUserId()] ??
        AccessLevel.read;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // declare functions
    void updateAfterRename(value) {
      if (value != null) {
        // Update recipe name
        DatabaseMgr().localMgr.updateRecipe(
          recipe.id,
          RecipeUpdate(id: recipe.id, name: value),
        );

        // make refresh recipes
        updateRecipes = "reloadRecipes";

        // reload local recipe
        Recipe? tmpRecipe = DatabaseMgr().localMgr.getRecipe(recipe.id);
        if (tmpRecipe != null) {
          setState(() {
            recipe = tmpRecipe;
          });
        }
      }
    }

    // load params
    if (shouldInit) {
      if (ModalRoute.of(context)?.settings.arguments != null) {
        final routeArgs =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
        if (routeArgs['recipe'] != null) {
          recipe = routeArgs['recipe']!;
          isNewRecipe = routeArgs['isNewRecipe'] ?? false;
          isEditMode = routeArgs['isEditMode'] ?? false;
        } else {
          Navigator.of(context).pushNamed(PageNotFound.route);
        }
      } else {
        Navigator.of(context).pushNamed(PageNotFound.route);
      }

      shouldInit = false;
    }

    // get is favorite recipe
    bool isFav = DatabaseMgr().localMgr.getUser()!.favoriteRecipes.contains(
      recipe.id,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic a) {
        if (didPop) {
          return;
        }
        Navigator.of(context).pop(updateRecipes);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            recipe.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (DatabaseMgr().isCompatible)
              isEditMode
                  ? Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: IconButton(
                        icon: const FaIcon(FontAwesomeIcons.penToSquare),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RecipeNamePage(currentName: recipe.name),
                            ),
                          ).then((value) => updateAfterRename(value));
                        },
                      ),
                    )
                  : PopupMenuButton(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (item) async {
                        switch (item) {
                          case "add_to_shopping_list":
                            return showAddToShoppingListSheet(context, recipe);
                          case "copy_into":
                            return showBookPickerDialog(
                              context: context,
                              books: DatabaseMgr().localMgr.getUserBooks(
                                getWritableOnly: true,
                              ),
                            ).then((bookId) async {
                              if (bookId != null) {
                                DatabaseMgr().localMgr.duplicateRecipe(
                                  recipe,
                                  bookId,
                                );
                                if (mounted)
                                  Navigator.pop(context, "reloadBooks");
                              }
                            });
                          case "share":
                            return Share.share(
                              'cuicuisine://recipe/${recipe.id}',
                              subject: recipe.name,
                            );
                          case "export_to_pdf":
                            exportRecipeToPdf(
                              recipe: recipe,
                              bookName: currentBook.name,
                              s: S.of(context),
                            );
                            return;
                          case "remove":
                            return showAlertDialog(
                              destructive: true,
                              context: context,
                              title: S.of(context).popup_delete_title,
                              action: S.of(context).popup_delete_title,
                              description:
                                  userAccess.index <= AccessLevel.write.index
                                  ? Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          S
                                              .of(context)
                                              .popup_delete_ownership_warning,
                                          textAlign: TextAlign.center,
                                        ),
                                        Text(
                                          S
                                              .of(context)
                                              .popup_delete_description_as_collaborator,
                                          textAlign: TextAlign.center,
                                        ),
                                        Text(
                                          recipe.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        Text(
                                          S
                                              .of(context)
                                              .popup_delete_description_user_warning,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    )
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          S
                                              .of(context)
                                              .popup_delete_description_as_owner,
                                          textAlign: TextAlign.center,
                                        ),
                                        Text(
                                          recipe.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        Text(
                                          S
                                              .of(context)
                                              .popup_delete_description_user_warning,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                            ).then((value) {
                              if (value != null && value) {
                                DatabaseMgr().localMgr.deleteRecipe(recipe.id);
                                if (mounted)
                                  Navigator.pop(context, "reloadRecipes");
                              }
                            });
                          default:
                            throw UnimplementedError();
                        }
                      },
                      itemBuilder: (context) => makeRecipePopupMenu(
                        context,
                        userAccess,
                        isRecipe: true,
                      ),
                    ),
          ],
        ),
        floatingActionButton:
            userAccess.index > AccessLevel.read.index &&
                DatabaseMgr().isCompatible
            ? FloatingActionButton(
                child: Icon(isEditMode ? FontAwesomeIcons.check : FontAwesomeIcons.penToSquare),
                onPressed: () {
                  setState(() {
                    isEditMode = !isEditMode;
                  });
                },
              )
            : null,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bool wide = constraints.maxWidth >= _twoColumnsWidth;
            final ingredients = RecipeIngredientsWidget(
              ingredients: recipe.recipeIngredients,
              defaultQuantity: recipe.quantity,
              quantityType: recipe.quantityType,
              recipeId: recipe.id,
              onEdit: isEditMode
                  ? () => _openEdition("ingredients", {
                        "id": recipe.id,
                        "ingredients": recipe.recipeIngredients,
                        "quantity": recipe.quantity,
                        "quantityType": recipe.quantityType,
                      })
                  : null,
            );
            final steps = RecipeStepsWidget(
              steps: recipe.steps,
              onEdit: isEditMode
                  ? () => _openEdition("steps", {"recipeId": recipe.id, "steps": recipe.steps})
                  : null,
            );
            // wines of the user's PLOC cellar (nothing when none matches);
            // edit mode: whether wine goes with this recipe at all
            final bool canEdit = userAccess.index > AccessLevel.read.index && DatabaseMgr().isCompatible;
            final bool hasCellar = DatabaseMgr().localMgr.getCellar() != null;
            final Widget wines = isEditMode
                ? (hasCellar
                    ? SectionCard(
                        title: S.of(context).cellar_suggestions,
                        icon: FontAwesomeIcons.wineGlass,
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(S.of(context).recipe_wine_switch),
                          subtitle: Text(S.of(context).recipe_wine_switch_help),
                          value: !recipe.noWine,
                          onChanged: (v) => _setNoWine(!v),
                        ),
                      )
                    : const SizedBox.shrink())
                : WineSuggestions(
                    wines: WinePairing.forRecipe(recipe),
                    onDisable: canEdit ? () => _setNoWine(true, fromView: true) : null,
                  );

            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1200 : 900),
                  child: Column(
                    children: [
                      _header(context, isFav: isFav),
                      const SizedBox(height: SectionCard.spacing),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: SectionCard.spacing),
                        child: Column(
                          children: [
                            RecipeTimeWidget(
                              preparationTime: recipe.preparationTime,
                              waitingTime: recipe.waitingTime,
                              cookingTime: recipe.cookingTime,
                              onEdit: isEditMode
                                  ? () => _openEdition("time", {
                                        "id": recipe.id,
                                        "preparation": recipe.preparationTime,
                                        "waiting": recipe.waitingTime,
                                        "cooking": recipe.cookingTime,
                                      })
                                  : null,
                            ),
                            RecipeTagsWidget(
                              key: ValueKey('tags_${recipe.id}'),
                              tags: DatabaseMgr().localMgr.getRecipeTags(recipe.id),
                              onEdit: isEditMode
                                  ? () => _openEdition("tags", {
                                        "currentTags": DatabaseMgr().localMgr.getRecipeTags(recipe.id),
                                        "id": recipe.id,
                                      })
                                  : null,
                            ),
                            // wide screen: ingredients (and wines) beside the steps
                            if (wide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 2, child: Column(children: [ingredients, wines])),
                                  const SizedBox(width: SectionCard.spacing),
                                  Expanded(flex: 3, child: steps),
                                ],
                              )
                            else ...[
                              ingredients,
                              steps,
                              wines,
                            ],
                            RecipeCommentsWidget(
                              recipeId: recipe.id,
                              comments: recipe.comments,
                              userAccess: userAccess,
                              onUpdate: () async {
                                updateRecipes = "reloadRecipes";
                                _reloadRecipe();
                              },
                              onRemove: (int index) async {
                                DatabaseMgr().localMgr.updateRecipe(
                                  recipe.id,
                                  RecipeUpdate(
                                    id: recipe.id,
                                    comments: List.from(recipe.comments)..removeAt(index),
                                  ),
                                );
                                updateRecipes = "reloadRecipes";
                                _reloadRecipe();
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 96),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Two columns (ingredients | steps) from this width.
  static const double _twoColumnsWidth = 840;

  /// No wine with this recipe (or wine again). From the suggestions: a toast
  /// says where to turn them back on.
  void _setNoWine(bool noWine, {bool fromView = false}) {
    DatabaseMgr().localMgr.updateRecipe(recipe.id, RecipeUpdate(id: recipe.id, noWine: noWine));
    updateRecipes = "reloadRecipes";
    _reloadRecipe();
    if (fromView) ToastNotifier().showInfo(S.of(context).recipe_no_wine_done);
  }

  void _reloadRecipe() {
    final Recipe? tmp = DatabaseMgr().localMgr.getRecipe(recipe.id);
    if (tmp != null && mounted) setState(() => recipe = tmp);
  }

  /// Opens an edition page of the recipe ("time", "tags", "ingredients"...)
  /// and reloads the recipe when it was updated.
  void _openEdition(String part, Map<String, dynamic> arguments) {
    Navigator.pushNamed(context, "${RecipePage.route}/${recipe.id}/edition/$part", arguments: arguments).then((value) {
      if (value == 'update') {
        updateRecipes = "reloadRecipes";
        _reloadRecipe();
      }
    });
  }

  /// Pictures, with the favorite star (view) or an edit button (edit mode).
  Widget _header(BuildContext context, {required bool isFav}) {
    return Stack(
      children: [
        MyImageSlideshow(
          recipeId: recipe.id,
          onTap: canOpenImagePopup && !isEditMode ? (image) => showImagePopup(context: context, image: image) : null,
        ),
        Positioned(
          top: 8,
          right: 8,
          child: isEditMode
              ? IconButton.filledTonal(
                  tooltip: S.of(context).edit,
                  icon: const FaIcon(FontAwesomeIcons.images, size: 18),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      "${RecipePage.route}/${recipe.id}/edition/images",
                      arguments: {"recipe": recipe},
                    ).then((_) => _reloadRecipe());
                  },
                )
              : IconButton(
                  onPressed: () {
                    DatabaseMgr().localMgr.toggleFavorite(recipe.id);
                    setState(() {});
                    // make refresh recipes
                    updateRecipes = "reloadRecipes";
                  },
                  // same star as the recipe list: outline when not favorite
                  icon: FaIcon(
                    isFav ? FontAwesomeIcons.solidStar : FontAwesomeIcons.star,
                    size: 21,
                    color: isFav ? StatusColors.favorite : ThemeMgr.getTheme(context)!.iconTheme.color,
                  ),
                ),
        ),
      ],
    );
  }
}
