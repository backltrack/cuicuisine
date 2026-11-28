import 'package:diacritic/diacritic.dart';
import 'package:flutter/foundation.dart';

import 'data_model.dart';

/// Recipe list sort options.
enum SortMethod {
  nameAsc,
  nameDesc,
  timeAsc,
  timeDesc,
  updatedDesc,
  updatedAsc;

  void sort(List<Recipe> recipes) {
    switch (this) {
      case SortMethod.nameAsc:
        recipes.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case SortMethod.nameDesc:
        recipes.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
      case SortMethod.timeAsc:
        recipes.sort((a, b) => a.getTotalTime().compareTo(b.getTotalTime()));
      case SortMethod.timeDesc:
        recipes.sort((a, b) => b.getTotalTime().compareTo(a.getTotalTime()));
      case SortMethod.updatedDesc:
        recipes.sort((a, b) => b.lastUpdate!.compareTo(a.lastUpdate!));
      case SortMethod.updatedAsc:
        recipes.sort((a, b) => a.lastUpdate!.compareTo(b.lastUpdate!));
    }
  }
}

/// Active recipe filters. Changes are notified so the list refreshes.
class RecipeFilter extends ChangeNotifier {
  bool _favoritesOnly = false;
  int _time = 0; // minutes, 0 = no time filter
  bool _isTimeMax = true; // true: "less than", false: "more than"
  final List<String> _ingredients = [];
  final List<Tag> _tags = [];

  bool get favoritesOnly => _favoritesOnly;
  int get time => _time;
  bool get isTimeMax => _isTimeMax;
  List<String> get ingredients => List.unmodifiable(_ingredients);
  List<Tag> get tags => List.unmodifiable(_tags);

  int get activeCount =>
      (_favoritesOnly ? 1 : 0) +
      (_time > 0 ? 1 : 0) +
      _ingredients.length +
      _tags.length;

  bool get isEmpty => activeCount == 0;

  set favoritesOnly(bool value) {
    if (_favoritesOnly == value) return;
    _favoritesOnly = value;
    notifyListeners();
  }

  set time(int minutes) {
    if (_time == minutes) return;
    _time = minutes;
    notifyListeners();
  }

  set isTimeMax(bool value) {
    if (_isTimeMax == value) return;
    _isTimeMax = value;
    notifyListeners();
  }

  bool hasIngredient(String name) => _ingredients.contains(name);

  void toggleIngredient(String name) {
    if (!_ingredients.remove(name)) _ingredients.add(name);
    notifyListeners();
  }

  bool hasTag(Tag tag) => _tags.any((t) => t.id == tag.id);

  void toggleTag(Tag tag) {
    final int index = _tags.indexWhere((t) => t.id == tag.id);
    if (index >= 0) {
      _tags.removeAt(index);
    } else {
      _tags.add(tag);
    }
    notifyListeners();
  }

  /// Independent copy, used as a draft by the filter page.
  RecipeFilter copy() => RecipeFilter()..assignFrom(this, notify: false);

  /// Replaces every value with the ones from [other] (e.g. applying a draft).
  void assignFrom(RecipeFilter other, {bool notify = true}) {
    _favoritesOnly = other._favoritesOnly;
    _time = other._time;
    _isTimeMax = other._isTimeMax;
    _ingredients
      ..clear()
      ..addAll(other._ingredients);
    _tags
      ..clear()
      ..addAll(other._tags);
    if (notify) notifyListeners();
  }

  void reset({bool notify = true}) {
    _favoritesOnly = false;
    _time = 0;
    _isTimeMax = true;
    _ingredients.clear();
    _tags.clear();
    if (notify) notifyListeners();
  }

  bool matches(Recipe recipe, AppUser? user) {
    if (_tags.isNotEmpty &&
        !_tags.every((tag) => recipe.tags.contains(tag.id))) {
      return false;
    }
    if (_ingredients.isNotEmpty) {
      final names = recipe.recipeIngredients
          .map((ri) => _normalize(ri.getName()))
          .toSet();
      if (!_ingredients.every((ing) => names.contains(_normalize(ing)))) {
        return false;
      }
    }
    if (_favoritesOnly &&
        !(user?.favoriteRecipes.contains(recipe.id) ?? false)) {
      return false;
    }
    if (_time > 0) {
      final int total = recipe.getTotalTime();
      if (_isTimeMax && total >= _time) return false;
      if (!_isTimeMax && total <= _time) return false;
    }
    return true;
  }

  static String _normalize(String s) =>
      removeDiacritics(s.toLowerCase().trim());
}
