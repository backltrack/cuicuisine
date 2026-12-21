import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cuicuisine/generated/l10n.dart';
import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/models/meal_plan_model.dart';
import 'package:cuicuisine/utilities/course_tags.dart';
import 'package:cuicuisine/utilities/menu_pdf.dart';
import 'package:cuicuisine/widgets/meal_plan_widgets/meal_plan_labels.dart';
import 'package:flutter/material.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('course tags in both languages', () {
    expect(CourseTags.courseOfTagName('Entrée'), 'starter');
    expect(CourseTags.courseOfTagName('main course'), 'main');
    expect(CourseTags.courseOfTagName('Plat'), 'main');
    expect(CourseTags.courseOfTagName('Apéritif'), 'other');
    expect(CourseTags.isCourseCategory('type de plat'), isTrue);
    expect(CourseTags.isCourseCategory('Course'), isTrue);
    expect(CourseTags.isCourseCategory('Saison'), isFalse);

    final book = Book(id: 'b', name: 'b', recipeIds: [], users: [], access: {}, bookIngredients: [],
        tags: [Tag(id: 't1', name: 'Hiver', category: 'Saison'), Tag(id: 't2', name: 'Apéritif', category: 'Type de plat')]);
    final recipe = Recipe(id: 'r', name: 'Olives', preparationTime: 0, cookingTime: 0, waitingTime: 0,
        tags: ['t1', 't2'], quantity: 4, recipeIngredients: [], steps: [], creationDate: DateTime(2026));
    expect(CourseTags.courseOfRecipe(recipe, book), ('other', 'Apéritif'));
    recipe.tags = ['t1'];
    expect(CourseTags.courseOfRecipe(recipe, book), isNull);
  });

  test('days and meals of a plan', () {
    final plan = MealPlan(id: 'p', name: 'Noël', ownerId: 'u', startDate: '2026-12-30', endDate: '2027-01-02', meals: [
      PlannedMeal(date: '2026-12-31', type: 'dinner'),
      PlannedMeal(date: '2026-12-31', type: 'breakfast'),
      PlannedMeal(date: '2027-01-01', type: 'other', customLabel: 'Brunch'),
    ]);
    expect(plan.days.map(dateToKey), ['2026-12-30', '2026-12-31', '2027-01-01', '2027-01-02']);
    expect(plan.mealsOf(DateTime(2026, 12, 31)).map((m) => m.type), ['breakfast', 'dinner']);
  });

  test('menu pdf: one page per day with meals', () async {
    await initializeDateFormatting('fr');
    final S s = await S.load(const Locale('fr'));
    final plan = MealPlan(id: 'p', name: 'Réveillon', ownerId: 'u', startDate: '2026-12-30', endDate: '2027-01-01', meals: [
      PlannedMeal(date: '2026-12-31', type: 'dinner', guests: 8, dishes: [
        PlannedDish(recipeId: '1', recipeName: 'Bûche au chocolat', course: 'dessert'),
        PlannedDish(recipeId: '2', recipeName: 'Velouté de châtaignes', course: 'starter'),
        PlannedDish(recipeId: '3', recipeName: 'Chapon farci aux marrons', course: 'main'),
        PlannedDish(recipeId: '4', recipeName: 'Gratin dauphinois', course: 'main'),
        PlannedDish(recipeId: '5', recipeName: 'Huîtres', course: 'other', customCourse: 'Apéritif'),
      ]),
      PlannedMeal(date: '2027-01-01', type: 'other', customLabel: 'Brunch', dishes: [
        PlannedDish(recipeId: '6', recipeName: 'Pancakes', course: 'main'),
      ]),
      PlannedMeal(date: '2027-01-01', type: 'lunch'), // no dish: not printed
    ]);
    expect(dishesByCourse(s, plan.meals.first.dishes).map((g) => g.$1),
        ['Entrée', 'Plat', 'Dessert', 'Apéritif']);
    final bytes = await ClassicMenuTemplate().build(plan, s, 'fr');
    expect(bytes.length, greaterThan(1000));
  });

  test('wine chosen for a dish: JSON, copy, old data', () {
    final dish = PlannedDish(recipeId: 'r', recipeName: 'Baeckeoffe', wineId: '12', wineLabel: 'Riesling 2024', wineColor: 'Blanc');
    final back = PlannedDish.fromJson(dish.toJson());
    expect((back.wineId, back.wineLabel, back.wineColor, back.hasWine), ('12', 'Riesling 2024', 'Blanc', true));
    expect(dish.copy().wineLabel, 'Riesling 2024');
    expect(PlannedDish.fromJson({'id': 'd', 'recipeId': 'r'}).hasWine, isFalse, reason: 'dishes from before the wine');
  });

  test('quantities: persons follow the guests, other units the dish', () {
    Recipe r(String type) => Recipe(id: 'r', name: 'r', preparationTime: 0, cookingTime: 0, waitingTime: 0, tags: [],
        quantity: 1, quantityType: type, recipeIngredients: [], steps: [], creationDate: DateTime(2026));
    for (final type in ['', 'personnes', 'Personnes', 'pers.', 'people', 'convives']) {
      expect(r(type).servesPersons, isTrue, reason: type);
    }
    for (final type in ['tarte', 'crêpes', 'pots', 'parts']) {
      expect(r(type).servesPersons, isFalse, reason: type);
    }
    final dish = PlannedDish(recipeId: 'r', recipeName: 'Tarte', quantity: 2);
    expect(PlannedDish.fromJson(dish.toJson()).quantity, 2);
    expect(dish.copy().quantity, 2);
    expect(PlannedDish.fromJson({'id': 'd', 'recipeId': 'r'}).quantity, 0, reason: "older dishes: the recipe's quantity");
  });
}
