import 'package:flutter/widgets.dart';

import '../../generated/l10n.dart';
import '../../models/meal_plan_model.dart';

String mealTypeLabel(S s, String type) {
  switch (type) {
    case 'breakfast':
      return s.menu_meal_breakfast;
    case 'lunch':
      return s.menu_meal_lunch;
    case 'snack':
      return s.menu_meal_snack;
    case 'dinner':
      return s.menu_meal_dinner;
    default:
      return s.menu_meal_other;
  }
}

/// "Brunch" for a custom meal, else the type label.
String mealLabel(BuildContext context, PlannedMeal meal) {
  final s = S.of(context);
  return meal.type == 'other' && meal.customLabel.isNotEmpty ? meal.customLabel : mealTypeLabel(s, meal.type);
}

String courseTypeLabel(S s, String course) {
  switch (course) {
    case 'starter':
      return s.menu_course_starter;
    case 'main':
      return s.menu_course_main;
    case 'dessert':
      return s.menu_course_dessert;
    default:
      return s.menu_course_other;
  }
}

String dishCourseLabel(S s, PlannedDish dish) =>
    dish.course == 'other' && dish.customCourse.isNotEmpty ? dish.customCourse : courseTypeLabel(s, dish.course);

/// Dishes grouped by course label, in course order (starter, main, dessert, others).
List<(String, List<PlannedDish>)> dishesByCourse(S s, List<PlannedDish> dishes) {
  final sorted = [...dishes]..sort((a, b) {
    int index(String c) {
      final int i = courses.indexOf(c);
      return i < 0 ? courses.length : i;
    }

    return index(a.course).compareTo(index(b.course));
  });
  final List<(String, List<PlannedDish>)> groups = [];
  for (final dish in sorted) {
    final String label = dishCourseLabel(s, dish);
    if (groups.isNotEmpty && groups.last.$1 == label) {
      groups.last.$2.add(dish);
    } else {
      groups.add((label, [dish]));
    }
  }
  return groups;
}
