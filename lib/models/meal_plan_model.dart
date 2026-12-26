import 'package:hive/hive.dart';
import 'package:objectid/objectid.dart';

import 'data_model.dart';

part 'meal_plan_model.g.dart';

/// Meal types, in the order of the day. Stored as strings (server and Hive).
const List<String> mealTypes = ['breakfast', 'lunch', 'snack', 'dinner', 'other'];

/// Courses, in the order of a meal. Stored as strings.
const List<String> courses = ['starter', 'main', 'dessert', 'other'];

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Dates are calendar days ("2026-11-30"), without time zone.
String dateToKey(DateTime date) => _dateKey(date);

DateTime keyToDate(String key) {
  final parts = key.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

@HiveType(typeId: 24)
class PlannedDish {
  @HiveField(0)
  String id;
  @HiveField(1)
  String recipeId;
  /// copy: shown even to members without access to the recipe's book
  @HiveField(2)
  String recipeName;
  @HiveField(3)
  String course;
  @HiveField(4)
  String customCourse;
  /// Wine chosen for the dish ('' = none), from the cellar of the member who
  /// chose it: PLOC id, plus a copy of its label and color shown to everyone.
  @HiveField(5, defaultValue: '')
  String wineId;
  @HiveField(6, defaultValue: '')
  String wineLabel;
  @HiveField(7, defaultValue: '')
  String wineColor;
  /// Wanted quantity in the recipe's own unit ("2 tartes"), for recipes not
  /// counted in persons (those follow the meal's guests). 0 = the recipe's.
  @HiveField(8, defaultValue: 0)
  int quantity;

  PlannedDish({
    String? id,
    required this.recipeId,
    required this.recipeName,
    this.course = 'main',
    this.customCourse = '',
    this.wineId = '',
    this.wineLabel = '',
    this.wineColor = '',
    this.quantity = 0,
  }) : id = id ?? ObjectId().hexString;

  bool get hasWine => wineLabel.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'recipeId': recipeId,
    'recipeName': recipeName,
    'course': course,
    'customCourse': customCourse,
    'wineId': wineId,
    'wineLabel': wineLabel,
    'wineColor': wineColor,
    'quantity': quantity,
  };

  factory PlannedDish.fromJson(Map<String, dynamic> data) => PlannedDish(
    id: data['id'] as String,
    recipeId: data['recipeId'] as String,
    recipeName: data['recipeName'] as String? ?? '',
    course: data['course'] as String? ?? 'main',
    customCourse: data['customCourse'] as String? ?? '',
    wineId: data['wineId'] as String? ?? '',
    wineLabel: data['wineLabel'] as String? ?? '',
    wineColor: data['wineColor'] as String? ?? '',
    quantity: (data['quantity'] as num?)?.toInt() ?? 0,
  );

  PlannedDish copy() => PlannedDish(
      id: id, recipeId: recipeId, recipeName: recipeName, course: course, customCourse: customCourse,
      wineId: wineId, wineLabel: wineLabel, wineColor: wineColor, quantity: quantity);
}

@HiveType(typeId: 23)
class PlannedMeal {
  @HiveField(0)
  String id;
  /// "2026-11-30"
  @HiveField(1)
  String date;
  @HiveField(2)
  String type;
  @HiveField(3)
  String customLabel;
  @HiveField(4)
  int guests;
  @HiveField(5)
  List<PlannedDish> dishes;
  /// Diets and allergies of this meal, on top of the menu's (keys of
  /// [dietKeys]) and custom excluded ingredients, as typed.
  @HiveField(6, defaultValue: [])
  List<String> diets;
  @HiveField(7, defaultValue: [])
  List<String> excludedIngredients;

  PlannedMeal({
    String? id,
    required this.date,
    this.type = 'lunch',
    this.customLabel = '',
    this.guests = 2,
    List<PlannedDish>? dishes,
    List<String>? diets,
    List<String>? excludedIngredients,
  }) : id = id ?? ObjectId().hexString,
       dishes = dishes ?? [],
       diets = diets ?? [],
       excludedIngredients = excludedIngredients ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'type': type,
    'customLabel': customLabel,
    'guests': guests,
    'dishes': dishes.map((d) => d.toJson()).toList(),
    'diets': diets,
    'excludedIngredients': excludedIngredients,
  };

  factory PlannedMeal.fromJson(Map<String, dynamic> data) => PlannedMeal(
    id: data['id'] as String,
    date: data['date'] as String,
    type: data['type'] as String? ?? 'lunch',
    customLabel: data['customLabel'] as String? ?? '',
    guests: (data['guests'] as num?)?.toInt() ?? 2,
    dishes: (data['dishes'] as List? ?? []).map((d) => PlannedDish.fromJson(d)).toList(),
    diets: List<String>.from(data['diets'] ?? const []),
    excludedIngredients: List<String>.from(data['excludedIngredients'] ?? const []),
  );

  PlannedMeal copy() => PlannedMeal(
    id: id,
    date: date,
    type: type,
    customLabel: customLabel,
    guests: guests,
    dishes: dishes.map((d) => d.copy()).toList(),
    diets: [...diets],
    excludedIngredients: [...excludedIngredients],
  );

  int get typeIndex {
    final int i = mealTypes.indexOf(type);
    return i < 0 ? mealTypes.length : i;
  }
}

@HiveType(typeId: 22)
class MealPlan extends HiveObject implements DatabaseObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String ownerId;
  @HiveField(3)
  String startDate;
  @HiveField(4)
  String endDate;
  @HiveField(5)
  List<String> users;
  @HiveField(6)
  Map<String, AccessLevel> access;
  @HiveField(7)
  List<PlannedMeal> meals;
  @HiveField(8)
  DateTime? lastUpdate;
  /// Diets and allergies of the whole menu (keys of [dietKeys]) and custom
  /// excluded ingredients, as typed.
  @HiveField(9, defaultValue: [])
  List<String> diets;
  @HiveField(10, defaultValue: [])
  List<String> excludedIngredients;

  MealPlan({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.startDate,
    required this.endDate,
    List<String>? users,
    Map<String, AccessLevel>? access,
    List<PlannedMeal>? meals,
    this.lastUpdate,
    List<String>? diets,
    List<String>? excludedIngredients,
  }) : users = users ?? [ownerId],
       access = access ?? {ownerId: AccessLevel.own},
       meals = meals ?? [],
       diets = diets ?? [],
       excludedIngredients = excludedIngredients ?? [];

  factory MealPlan.fromJson(Map<String, dynamic> data) => MealPlan(
    id: data['id'] as String,
    name: data['name'] as String? ?? '',
    ownerId: data['ownerId'] as String,
    startDate: data['startDate'] as String,
    endDate: data['endDate'] as String,
    users: List<String>.from(data['users'] ?? const []),
    access: (data['access'] as Map<String, dynamic>? ?? {}).map(
      (k, v) => MapEntry(k, AccessLevel.values[(v as num).toInt()]),
    ),
    meals: (data['meals'] as List? ?? []).map((m) => PlannedMeal.fromJson(m)).toList(),
    lastUpdate: data['lastUpdate'] != null ? DateTime.parse(data['lastUpdate']) : null,
    diets: List<String>.from(data['diets'] ?? const []),
    excludedIngredients: List<String>.from(data['excludedIngredients'] ?? const []),
  );

  void copyFromPlan(MealPlan other) {
    name = other.name;
    ownerId = other.ownerId;
    startDate = other.startDate;
    endDate = other.endDate;
    users = [...other.users];
    access = {...other.access};
    meals = other.meals.map((m) => m.copy()).toList();
    lastUpdate = other.lastUpdate;
    diets = [...other.diets];
    excludedIngredients = [...other.excludedIngredients];
  }

  bool canWrite(String? userId) =>
      userId != null && (access[userId]?.index ?? -1) >= AccessLevel.write.index;

  /// Every day of the period.
  List<DateTime> get days {
    final DateTime start = keyToDate(startDate);
    final DateTime end = keyToDate(endDate);
    return [for (DateTime d = start; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) d];
  }

  /// Meals of a day, in the order of the day.
  List<PlannedMeal> mealsOf(DateTime day) {
    final String key = dateToKey(day);
    return meals.where((m) => m.date == key).toList()..sort((a, b) => a.typeIndex.compareTo(b.typeIndex));
  }
}

// ── Queued operations ─────────────────────────────────────────────────

@HiveType(typeId: 25)
class MealPlanUpdate implements DatabaseObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String? name;
  @HiveField(2)
  String? startDate;
  @HiveField(3)
  String? endDate;
  @HiveField(4)
  List<String>? diets;
  @HiveField(5)
  List<String>? excludedIngredients;

  MealPlanUpdate({required this.id, this.name, this.startDate, this.endDate, this.diets, this.excludedIngredients});

  Map<String, dynamic> toJson() => {
    'id': id,
    if (name != null) 'name': name,
    if (startDate != null) 'startDate': startDate,
    if (endDate != null) 'endDate': endDate,
    if (diets != null) 'diets': diets,
    if (excludedIngredients != null) 'excludedIngredients': excludedIngredients,
  };
}

@HiveType(typeId: 26)
class PlannedMealsUpsert implements DatabaseObject {
  @HiveField(0)
  String planId;
  @HiveField(1)
  List<PlannedMeal> meals;

  PlannedMealsUpsert({required this.planId, required this.meals});

  Map<String, dynamic> toJson() => {'planId': planId, 'meals': meals.map((m) => m.toJson()).toList()};
}

@HiveType(typeId: 27)
class PlannedMealsDelete implements DatabaseObject {
  @HiveField(0)
  String planId;
  @HiveField(1)
  List<String> mealIds;

  PlannedMealsDelete({required this.planId, required this.mealIds});

  Map<String, dynamic> toJson() => {'planId': planId, 'mealIds': mealIds};
}
