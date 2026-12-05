import 'package:flutter/material.dart';

import '../database/database_mgr.dart';
import '../generated/l10n.dart';
import '../models/data_model.dart';
import '../widgets/core_widgets/alert_dialog.dart';
import 'open_recipe.dart';
import 'recipe_import_parser.dart';
import 'toast_notifier.dart';

/// Ingredient → recipe links ("pâte brisée" in a pie → the shortcrust recipe).
class RecipeLinks {
  RecipeLinks._();

  /// Same name, ignoring case, accents, plurals and small words, one name
  /// containing the other as whole words: "pâte brisée" ↔ "Pâte brisée maison".
  static bool matches(String ingredientName, String recipeName) {
    final String a = RecipeImportParser.normalizeName(ingredientName);
    final String b = RecipeImportParser.normalizeName(recipeName);
    if (a.length < 3 || b.length < 3) return false;
    return ' $b '.contains(' $a ') || ' $a '.contains(' $b ');
  }

  /// Recipes of the user's books whose name matches the ingredient, shortest
  /// names first (the closest).
  static List<(Recipe, Book)> suggestions(String ingredientName, {String? excludeRecipeId}) {
    final localMgr = DatabaseMgr().localMgr;
    return [
      for (final book in localMgr.getUserBooks())
        for (final recipe in localMgr.getRecipesFromBook(book.id))
          if (recipe.id != excludeRecipeId && matches(ingredientName, recipe.name)) (recipe, book),
    ]..sort((x, y) => x.$1.name.length.compareTo(y.$1.name.length));
  }

  /// The linked recipe, when it is on this device (the user can read its book).
  static Recipe? linkedRecipe(Ingredient ingredient) =>
      ingredient.recipeId == null ? null : DatabaseMgr().localMgr.getRecipe(ingredient.recipeId!);

  /// Opens the recipe linked to [ingredient] of [fromRecipeId]. Not readable:
  /// offers to ask the owners of its book for access (the whole book).
  static Future<void> open(BuildContext context, Ingredient ingredient, {required String fromRecipeId}) async {
    final String? recipeId = ingredient.recipeId;
    if (recipeId == null) return;
    if (linkedRecipe(ingredient) != null) {
      await openRecipeFromAnyBook(context, recipeId);
      return;
    }
    final s = S.of(context);
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.menu_locked_title,
      action: s.menu_request_access,
      description: Text(s.ingredient_locked_description, textAlign: TextAlign.center),
    );
    if (ok != true) return;
    final String? status = await DatabaseMgr().remoteMgr.requestRecipeAccess(recipeId, fromRecipeId: fromRecipeId);
    switch (status) {
      case 'sent':
        ToastNotifier().showSuccess(s.menu_access_requested);
      case 'already_member':
        ToastNotifier().showInfo(s.menu_access_already);
      case 'not_found':
        ToastNotifier().showWarning(s.deeplink_recipe_not_found);
      default:
        ToastNotifier().showError(s.connexion_needed2);
    }
  }
}
