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

/// Element of a condition: a tag or an ingredient name.
@immutable
class FilterItem {
  final Tag? tag;
  final String? ingredient;

  const FilterItem.tag(Tag this.tag) : ingredient = null;
  const FilterItem.ingredient(String this.ingredient) : tag = null;

  bool get isTag => tag != null;

  /// Same tag id, or same ingredient name ignoring case and accents.
  String get key => isTag ? 'tag:${tag!.id}' : 'ing:${RecipeFilter.normalize(ingredient!)}';

  bool matches(Recipe recipe, Set<String> normalizedIngredients) => isTag
      ? recipe.tags.contains(tag!.id)
      : normalizedIngredients.contains(RecipeFilter.normalize(ingredient!));

  @override
  bool operator ==(Object other) => other is FilterItem && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// A group of items: "any of" them (OR), or "none of" them ([exclude], NOT).
/// The conditions of a filter are combined with AND.
class FilterCondition {
  final List<FilterItem> items;
  bool exclude;

  FilterCondition({List<FilterItem>? items, this.exclude = false}) : items = items ?? [];

  /// A single "any of" item: what the basic mode shows and edits.
  bool get isSimple => !exclude && items.length == 1;

  bool matches(Recipe recipe, Set<String> normalizedIngredients) {
    if (items.isEmpty) return true;
    final bool any = items.any((i) => i.matches(recipe, normalizedIngredients));
    return exclude ? !any : any;
  }

  FilterCondition copy() => FilterCondition(items: [...items], exclude: exclude);
}

/// Active recipe filters. Changes are notified so the list refreshes.
///
/// Tags and ingredients are always stored as [conditions] combined with AND.
/// The basic mode only uses simple ones (one item each: the same AND as
/// before); the advanced mode groups items with OR and excludes with NOT.
class RecipeFilter extends ChangeNotifier {
  bool _favoritesOnly = false;
  int _time = 0; // minutes, 0 = no time filter
  bool _isTimeMax = true; // true: "less than", false: "more than"
  final List<FilterCondition> _conditions = [];

  bool get favoritesOnly => _favoritesOnly;
  int get time => _time;
  bool get isTimeMax => _isTimeMax;
  List<FilterCondition> get conditions => List.unmodifiable(_conditions);

  /// Conditions with items (an empty one, being edited, filters nothing).
  Iterable<FilterCondition> get _activeConditions => _conditions.where((c) => c.items.isNotEmpty);

  /// Conditions the basic mode cannot show (OR, NOT).
  int get complexCount => _activeConditions.where((c) => !c.isSimple).length;

  int get activeCount => (_favoritesOnly ? 1 : 0) + (_time > 0 ? 1 : 0) + _activeConditions.length;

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

  // ── Basic mode: one simple condition per selected item ───────────────

  int _simpleIndex(FilterItem item) => _conditions.indexWhere((c) => c.isSimple && c.items.first == item);

  bool hasItem(FilterItem item) => _simpleIndex(item) >= 0;

  void toggleItem(FilterItem item) {
    final int index = _simpleIndex(item);
    if (index >= 0) {
      _conditions.removeAt(index);
    } else {
      _conditions.add(FilterCondition(items: [item]));
    }
    notifyListeners();
  }

  bool hasIngredient(String name) => hasItem(FilterItem.ingredient(name));
  void toggleIngredient(String name) => toggleItem(FilterItem.ingredient(name));
  bool hasTag(Tag tag) => hasItem(FilterItem.tag(tag));
  void toggleTag(Tag tag) => toggleItem(FilterItem.tag(tag));

  /// Back to the basic mode: drops the OR / NOT conditions.
  void keepSimpleOnly() {
    _conditions.removeWhere((c) => !c.isSimple);
    notifyListeners();
  }

  // ── Advanced mode ────────────────────────────────────────────────────

  void addCondition(FilterCondition condition) {
    _conditions.add(condition);
    notifyListeners();
  }

  void removeCondition(FilterCondition condition) {
    _conditions.remove(condition);
    notifyListeners();
  }

  void setItems(FilterCondition condition, List<FilterItem> items) {
    condition.items
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  void removeItem(FilterCondition condition, FilterItem item) {
    condition.items.remove(item);
    notifyListeners();
  }

  void setExclude(FilterCondition condition, bool exclude) {
    if (condition.exclude == exclude) return;
    condition.exclude = exclude;
    notifyListeners();
  }

  /// Without the empty conditions left while editing.
  void dropEmptyConditions({bool notify = true}) {
    _conditions.removeWhere((c) => c.items.isEmpty);
    if (notify) notifyListeners();
  }

  // ── Copies ───────────────────────────────────────────────────────────

  /// Independent copy, used as a draft by the filter page.
  RecipeFilter copy() => RecipeFilter()..assignFrom(this, notify: false);

  /// Replaces every value with the ones from [other] (e.g. applying a draft).
  void assignFrom(RecipeFilter other, {bool notify = true}) {
    _favoritesOnly = other._favoritesOnly;
    _time = other._time;
    _isTimeMax = other._isTimeMax;
    _conditions
      ..clear()
      ..addAll(other._conditions.map((c) => c.copy()));
    if (notify) notifyListeners();
  }

  void reset({bool notify = true}) {
    _favoritesOnly = false;
    _time = 0;
    _isTimeMax = true;
    _conditions.clear();
    if (notify) notifyListeners();
  }

  bool matches(Recipe recipe, AppUser? user) {
    if (_favoritesOnly && !(user?.favoriteRecipes.contains(recipe.id) ?? false)) {
      return false;
    }
    if (_time > 0) {
      final int total = recipe.getTotalTime();
      if (_isTimeMax && total >= _time) return false;
      if (!_isTimeMax && total <= _time) return false;
    }
    final conditions = _activeConditions.toList();
    if (conditions.isEmpty) return true;
    final Set<String> names = conditions.any((c) => c.items.any((i) => !i.isTag))
        ? recipe.recipeIngredients.map((ri) => normalize(ri.getName())).toSet()
        : const {};
    return conditions.every((c) => c.matches(recipe, names));
  }

  static String normalize(String s) => removeDiacritics(s.toLowerCase().trim());
}
