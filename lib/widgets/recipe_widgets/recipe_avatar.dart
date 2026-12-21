import 'package:flutter/material.dart';

import '../../database/database_mgr.dart';
import '../../models/data_model.dart';
import '../../themes/theme_mgr.dart';

/// Round picture of a recipe: its first image, or the default image when it has
/// none or when the recipe is not on this device. Used by the recipe list tiles
/// and the meal plan dishes.
class RecipeAvatar extends StatefulWidget {
  /// null: recipe not accessible (default image)
  final Recipe? recipe;
  final double radius;

  const RecipeAvatar({super.key, required this.recipe, required this.radius});

  @override
  State<RecipeAvatar> createState() => _RecipeAvatarState();
}

class _RecipeAvatarState extends State<RecipeAvatar> {
  Future<Image>? _imageFuture;
  /// Recipe and picture shown: kept here, because the recipe is a Hive object
  /// changed in place (old and new widget hold the same, already updated one).
  String? _recipeId;
  String? _pictureId;

  @override
  void initState() {
    super.initState();
    _updateImageFuture();
  }

  @override
  void didUpdateWidget(RecipeAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // another recipe, or its first picture replaced / reordered / removed
    if (widget.recipe?.id != _recipeId || widget.recipe?.pictures.firstOrNull != _pictureId) {
      _updateImageFuture();
    }
  }

  void _updateImageFuture() {
    final recipe = widget.recipe;
    _recipeId = recipe?.id;
    _pictureId = recipe?.pictures.firstOrNull;
    _imageFuture = recipe != null && _pictureId != null
        ? DatabaseMgr().localMgr.getRecipeImage(recipe.id, _pictureId!)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    const defaultImage = AssetImage("assets/images/default_circle_image.png");
    final theme = ThemeMgr.getTheme(context)!;

    if (_imageFuture == null) {
      return CircleAvatar(maxRadius: widget.radius, backgroundImage: defaultImage, backgroundColor: theme.cardColor);
    }
    return FutureBuilder<Image>(
      future: _imageFuture,
      builder: (context, snapshot) => snapshot.hasData
          ? CircleAvatar(
              maxRadius: widget.radius,
              foregroundImage: snapshot.data!.image,
              backgroundColor: theme.primaryColorDark,
            )
          : CircleAvatar(maxRadius: widget.radius, backgroundImage: defaultImage, backgroundColor: theme.primaryColorDark),
    );
  }
}
