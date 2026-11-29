import 'package:flutter/material.dart';

import '../database/database_mgr.dart';
import '../generated/l10n.dart';
import '../models/data_model.dart';
import '../pages/recipes/recipe_page.dart';
import 'toast_notifier.dart';

/// Opens a recipe of any of the user's books. The recipe page works on the
/// "current book": it is switched to the recipe's book while the page is open,
/// then restored. Shows a warning when the recipe is not on this device.
Future<void> openRecipeFromAnyBook(BuildContext context, String recipeId) async {
  final localMgr = DatabaseMgr().localMgr;
  final Recipe? recipe = localMgr.getRecipe(recipeId);
  final Book? book = recipe != null ? localMgr.findBookForRecipe(recipe.id) : null;
  if (recipe == null || book == null) {
    ToastNotifier().showWarning(S.of(context).deeplink_recipe_not_found);
    return;
  }
  final navigator = Navigator.of(context);
  final String? previous = localMgr.getCurrentBookId();
  await localMgr.saveCurrentBookId(book.id);
  await navigator.pushNamed("${RecipePage.route}/${recipe.id}", arguments: {'recipe': recipe});
  if (previous != null) await localMgr.saveCurrentBookId(previous);
}
