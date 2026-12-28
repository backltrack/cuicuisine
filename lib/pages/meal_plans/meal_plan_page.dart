import 'package:file_picker/file_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../widgets/core_widgets/my_text_field.dart';
import '../../widgets/core_widgets/neutral_style.dart';
import '../../database/database_mgr.dart';
import '../../database/hive_db.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/data_model.dart';
import '../../models/meal_plan_model.dart';
import '../../models/shopping_model.dart';
import '../../utilities/aisle_resolver.dart';
import '../../utilities/course_tags.dart';
import '../../utilities/menu_pdf.dart';
import '../../utilities/shopping_merger.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/meal_plan_widgets/meal_plan_labels.dart';
import '../../widgets/shopping_widgets/shopping_add_flow.dart';
import 'meal_plan_share_page.dart';
import 'meal_plans_page.dart';
import 'recipe_picker_page.dart';
import '../../widgets/core_widgets/icon_menu_item.dart';
import '../common/name_entry_page.dart';
import '../../widgets/recipe_widgets/quantity_selector_widget.dart';
import '../../widgets/recipe_widgets/recipe_avatar.dart';
import '../../utilities/open_recipe.dart';
import '../../models/cellar_model.dart';
import '../../themes/colors.dart';
import '../../widgets/cellar_widgets/wine_picker_sheet.dart';
import '../../utilities/wine_pairing.dart';
import '../../utilities/diet_constraints.dart';
import '../../widgets/meal_plan_widgets/diet_widgets.dart';

class MealPlanPage extends StatefulWidget {
  final String planId;

  const MealPlanPage({super.key, required this.planId});

  @override
  State<MealPlanPage> createState() => _MealPlanPageState();
}

class _MealPlanPageState extends State<MealPlanPage> {
  HiveConnector get _localMgr => DatabaseMgr().localMgr;

  // ── Meals and dishes ───────────────────────────────────────────────

  Future<void> _addMeal(MealPlan plan, DateTime day) async {
    // default guests: the last meal planned
    final int guests = plan.meals.isNotEmpty ? plan.meals.last.guests : 2;
    final meal = await showDialog<PlannedMeal>(
      context: context,
      builder: (_) => _MealDialog(meal: PlannedMeal(date: dateToKey(day), guests: guests), isNew: true),
    );
    if (meal != null) await _localMgr.upsertMeals(plan.id, [meal]);
  }

  Future<void> _editMeal(MealPlan plan, PlannedMeal meal) async {
    final edited = await showDialog<PlannedMeal>(
      context: context,
      builder: (_) => _MealDialog(meal: meal.copy(), isNew: false),
    );
    if (edited != null) await _localMgr.upsertMeals(plan.id, [edited]);
  }

  Future<void> _deleteMeal(MealPlan plan, PlannedMeal meal) async {
    final s = S.of(context);
    final bool? ok = await showAlertDialog(
      destructive: true,
      context: context,
      title: s.menu_delete_meal,
      action: s.remove_button,
      description: Text(mealLabel(context, meal), textAlign: TextAlign.center),
    );
    if (ok == true) await _localMgr.deleteMeals(plan.id, [meal.id]);
  }

  Future<void> _addDish(MealPlan plan, PlannedMeal meal) async {
    final picked = await Navigator.of(context).push<(Recipe, Book)>(
      MaterialPageRoute(builder: (_) => RecipePickerPage(diets: DietConstraints.effective(plan, meal))),
    );
    if (picked == null || !mounted) return;
    final (recipe, book) = picked;
    final (String, String) current = CourseTags.courseOfRecipe(recipe, book) ?? ('main', '');
    final choice = await showDialog<(String, String)>(
      context: context,
      builder: (_) => _CourseDialog(course: current.$1, customCourse: current.$2, canTag: CourseTags.canTag(book)),
    );
    if (choice == null || !mounted) return;

    final updated = meal.copy()
      ..dishes.add(PlannedDish(
        recipeId: recipe.id,
        recipeName: recipe.name,
        course: choice.$1,
        customCourse: choice.$2,
      ));
    await _localMgr.upsertMeals(plan.id, [updated]);
    if (!mounted) return;
    if (choice != current) {
      await CourseTags.setRecipeCourse(recipe, book, choice.$1, choice.$2, LocaleMgr.getLocale(context));
    }
  }

  Future<void> _changeCourse(MealPlan plan, PlannedMeal meal, PlannedDish dish) async {
    final Recipe? recipe = _localMgr.getRecipe(dish.recipeId);
    final Book? book = recipe != null ? _localMgr.findBookForRecipe(recipe.id) : null;
    final choice = await showDialog<(String, String)>(
      context: context,
      builder: (_) => _CourseDialog(course: dish.course, customCourse: dish.customCourse, canTag: CourseTags.canTag(book)),
    );
    if (choice == null || !mounted) return;
    final updated = meal.copy();
    final target = updated.dishes.firstWhere((d) => d.id == dish.id);
    target.course = choice.$1;
    target.customCourse = choice.$2;
    await _localMgr.upsertMeals(plan.id, [updated]);
    if (recipe != null && mounted) {
      await CourseTags.setRecipeCourse(recipe, book, choice.$1, choice.$2, LocaleMgr.getLocale(context));
    }
  }

  /// Wine of the user's cellar for a dish (suggestions first); shown with the
  /// dish to every member of the menu.
  Future<void> _chooseWine(MealPlan plan, PlannedMeal meal, PlannedDish dish) async {
    final CellarWine? wine = await showWinePicker(context, dish);
    if (wine == null) return;
    await _setWine(plan, meal, dish, wine);
  }

  Future<void> _setWine(MealPlan plan, PlannedMeal meal, PlannedDish dish, CellarWine? wine) async {
    final updated = meal.copy();
    updated.dishes.firstWhere((d) => d.id == dish.id)
      ..wineId = wine?.id ?? ''
      ..wineLabel = wine?.label ?? ''
      ..wineColor = wine?.color ?? '';
    await _localMgr.upsertMeals(plan.id, [updated]);
  }

  /// Quantity of a dish whose recipe is not counted in persons ("2 tartes").
  Future<void> _changeQuantity(MealPlan plan, PlannedMeal meal, PlannedDish dish, Recipe recipe) async {
    final int? quantity = await showDialog<int>(
      context: context,
      builder: (_) => _DishQuantityDialog(
        dishName: dish.recipeName,
        quantity: dish.quantity > 0 ? dish.quantity : recipe.quantity,
        quantityType: recipe.quantityType,
      ),
    );
    if (quantity == null) return;
    final updated = meal.copy();
    updated.dishes.firstWhere((d) => d.id == dish.id).quantity = quantity;
    await _localMgr.upsertMeals(plan.id, [updated]);
  }

  Future<void> _removeDish(MealPlan plan, PlannedMeal meal, PlannedDish dish) async {
    await _localMgr.upsertMeals(plan.id, [meal.copy()..dishes.removeWhere((d) => d.id == dish.id)]);
  }

  Future<void> _openRecipe(PlannedDish dish) => openRecipeFromAnyBook(context, dish.recipeId);

  /// Diets and allergies of the whole menu.
  Future<void> _editPlanDiets(MealPlan plan) async {
    final s = S.of(context);
    final DietConstraints? edited = await showDietEditor(
      context,
      title: s.diet_title,
      initial: DietConstraints.ofPlan(plan),
    );
    if (edited == null) return;
    await _localMgr.updateMealPlanDiets(plan.id, edited.diets, edited.excluded);
  }

  // ── Menu actions ───────────────────────────────────────────────────

  Future<void> _onMenu(MealPlan plan, String action) async {
    final s = S.of(context);
    final navigator = Navigator.of(context);
    switch (action) {
      case 'shopping':
        await _addToShoppingList(plan);
      case 'pdf':
        await _exportPdf(plan);
      case 'edit':
        final result = await showMealPlanEditor(
          context,
          initialName: plan.name,
          initialRange: DateTimeRange(start: keyToDate(plan.startDate), end: keyToDate(plan.endDate)),
        );
        if (result == null || !mounted) return;
        final String start = dateToKey(result.$2.start);
        final String end = dateToKey(result.$2.end);
        final bool loosesMeals = plan.meals.any((m) => m.date.compareTo(start) < 0 || m.date.compareTo(end) > 0);
        if (loosesMeals) {
          final bool? ok = await showAlertDialog(
            action: s.common_continue,
            destructive: true,
            context: context,
            title: s.menu_edit,
            description: Text(s.menu_period_shrink_confirm, textAlign: TextAlign.center),
          );
          if (ok != true) return;
        }
        await _localMgr.updateMealPlan(plan.id, name: result.$1, start: result.$2.start, end: result.$2.end);
      case 'delete':
        final bool? ok = await showAlertDialog(
          destructive: true,
          context: context,
          title: s.menu_delete,
          action: s.remove_button,
          description: Text(s.menu_delete_confirm(plan.name), textAlign: TextAlign.center),
        );
        if (ok == true) {
          await _localMgr.deleteMealPlan(plan.id);
          navigator.pop();
        }
      case 'share':
        final left = await navigator.push(MaterialPageRoute(builder: (_) => MealPlanSharePage(planId: plan.id)));
        if (left == true && mounted) navigator.pop();
    }
  }

  Future<void> _exportPdf(MealPlan plan) async {
    final s = S.of(context);
    final TextStyle textStyle = Theme.of(context).textTheme.bodyLarge!;
    Widget option(MenuPdfTemplate template, IconData icon, String title, String help) => SimpleDialogOption(
          onPressed: () => Navigator.pop(context, template),
          child: Row(
            children: [
              FaIcon(icon, size: 20, color: textStyle.color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textStyle.copyWith(fontWeight: FontWeight.bold)),
                    Text(help, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        );
    final MenuPdfTemplate? template = await showDialog<MenuPdfTemplate>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(s.menu_pdf_format),
        children: [
          option(ClassicMenuTemplate(), FontAwesomeIcons.bookOpen, s.menu_pdf_classic, s.menu_pdf_classic_help),
          option(CompactMenuTemplate(), FontAwesomeIcons.tableList, s.menu_pdf_compact, s.menu_pdf_compact_help),
        ],
      ),
    );
    if (template == null || !mounted) return;
    try {
      final bytes = await template.build(plan, s, LocaleMgr.getLocale(context));
      final String? path = await FilePicker.platform.saveFile(
        dialogTitle: s.menu_export_pdf,
        fileName: '${plan.name}.pdf',
        bytes: bytes,
      );
      if (path != null || kIsWeb) ToastNotifier().showSuccess(s.menu_pdf_exported);
    } catch (e) {
      ToastNotifier().showError(e.toString());
    }
  }

  Future<String?> _askListName(String initial) {
    final s = S.of(context);
    return askName(
      context,
      title: s.shopping_new_list,
      label: s.shopping_list_name,
      buttonLabel: s.common_save,
      icon: FontAwesomeIcons.listUl,
      initialName: initial,
    );
  }

  /// All the dishes, quantities for each meal's guests; offers to clear the list first.
  Future<void> _addToShoppingList(MealPlan plan) async {
    final s = S.of(context);
    final lists = writableShoppingLists();
    final TextStyle textStyle = Theme.of(context).textTheme.bodyLarge!;
    // an existing list, or 'new' to create one
    final Object? choice = await showDialog<Object>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(s.shopping_add_to_list),
        children: [
          ...lists.map((l) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, l),
                child: Text(shoppingListDisplayName(context, l), style: textStyle),
              )),
          if (lists.isNotEmpty) const Divider(),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'new'),
            child: Row(
              children: [
                FaIcon(FontAwesomeIcons.plus, size: 20, color: textStyle.color),
                const SizedBox(width: 8),
                Text(s.shopping_new_list, style: textStyle.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    final ShoppingList list;
    if (choice is ShoppingList) {
      list = choice;
    } else {
      final String? name = await _askListName(plan.name);
      if (name == null || name.isEmpty || !mounted) return;
      list = await _localMgr.addShoppingList(name);
    }
    if (!mounted) return;
    final String listName = shoppingListDisplayName(context, list);

    if (list.items.isNotEmpty) {
      final bool? clear = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.menu_clear_list_first_title),
          content: Text(s.menu_clear_list_first_description(listName)),
          actions: [
            TextButton(style: neutralTextButtonStyle(context), onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
            ElevatedButton(onPressed: () => Navigator.pop(context, false), child: Text(s.menu_keep)),
            ElevatedButton(
              style: destructiveButtonStyle(context),
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.menu_clear),
            ),
          ],
        ),
      );
      if (clear == null || !mounted) return;
      if (clear) await _localMgr.deleteShoppingItems(list.id, list.items.map((i) => i.id).toList());
    }
    if (!mounted) return;

    final aisles = AisleResolver.current(LocaleMgr.getLocale(context));
    final candidates = <ShoppingCandidate>[];
    final Set<String> missing = {};
    for (final meal in plan.meals) {
      for (final dish in meal.dishes) {
        final Recipe? recipe = _localMgr.getRecipe(dish.recipeId);
        if (recipe == null) {
          missing.add(dish.recipeId);
          continue;
        }
        // persons: the meal's guests; other units ("tarte"): the dish's own quantity
        final int wanted = recipe.servesPersons ? meal.guests : (dish.quantity > 0 ? dish.quantity : recipe.quantity);
        final double ratio = recipe.quantity > 0 ? wanted / recipe.quantity : 1;
        candidates.addAll(recipeShoppingCandidates(recipe, ratio, aisles));
      }
    }
    final int? count = await addCandidatesToShoppingList(context, list, candidates);
    if (count == null) return;
    ToastNotifier().showSuccess(s.shopping_added(count, listName));
    if (missing.isNotEmpty) ToastNotifier().showWarning(s.menu_missing_recipes(missing.length));
  }

  // ── UI ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ValueListenableBuilder<Box<MealPlan>>(
      valueListenable: _localMgr.mealPlansListenable(),
      builder: (context, _, _) {
        final MealPlan? plan = _localMgr.getMealPlan(widget.planId);
        if (plan == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(s.menu_none)));
        final String? me = _localMgr.getUserId();
        final bool canWrite = plan.canWrite(me);
        final bool isOwner = plan.ownerId == me;
        final DateFormat dayFormat = DateFormat('EEEE d MMMM', LocaleMgr.getLocale(context));
        final Widget? dietsCard = _dietsCard(context, plan, canWrite);

        return Scaffold(
          appBar: AppBar(
            title: Text(plan.name),
            actions: [
              IconButton(
                tooltip: s.menu_share,
                icon: Icon(plan.users.length > 1 ? FontAwesomeIcons.userGroup : FontAwesomeIcons.userPlus),
                onPressed: () => _onMenu(plan, 'share'),
              ),
              PopupMenuButton<String>(
                onSelected: (a) => _onMenu(plan, a),
                itemBuilder: (_) => [
                  iconMenuItem(context, value: 'shopping', label: s.shopping_add_to_list, icon: FontAwesomeIcons.cartPlus),
                  iconMenuItem(context, value: 'pdf', label: s.menu_export_pdf, icon: FontAwesomeIcons.filePdf),
                  if (canWrite) iconMenuItem(context, value: 'edit', label: s.menu_edit, icon: FontAwesomeIcons.penToSquare),
                  if (isOwner) iconMenuItem(context, value: 'delete', label: s.menu_delete, icon: FontAwesomeIcons.trashCan),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => DatabaseMgr().synchronization.sync(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
              children: [
                if (dietsCard != null) dietsCard,
                ...plan.days.map((day) {
                  final String label = dayFormat.format(day);
                  return _dayCard(
                    context,
                    plan,
                    day,
                    label[0].toUpperCase() + label.substring(1),
                    canWrite,
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Diets of the whole menu; a discreet button when there are none.
  Widget? _dietsCard(BuildContext context, MealPlan plan, bool canWrite) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final DietConstraints diets = DietConstraints.ofPlan(plan);
    if (diets.isEmpty) {
      if (!canWrite) return null;
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: theme.textTheme.bodyLarge!.color),
          icon: const FaIcon(FontAwesomeIcons.carrot, size: 16),
          label: Text(s.diet_add),
          onPressed: () => _editPlanDiets(plan),
        ),
      );
    }
    return NeutralCard(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(s.diet_title, style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold))),
                if (canWrite)
                  IconButton(
                    tooltip: s.diet_title,
                    icon: FaIcon(FontAwesomeIcons.pen, size: 16, color: theme.textTheme.bodyLarge!.color),
                    onPressed: () => _editPlanDiets(plan),
                  ),
              ],
            ),
            DietChips(constraints: diets),
          ],
        ),
      ),
    );
  }

  Widget _dayCard(BuildContext context, MealPlan plan, DateTime day, String label, bool canWrite) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final meals = plan.mealsOf(day);

    return NeutralCard(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.displayMedium),
            if (meals.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(s.menu_empty_day, style: theme.textTheme.bodyMedium),
              ),
            for (final meal in meals) _mealBlock(context, plan, meal, canWrite),
            if (canWrite)
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: theme.textTheme.bodyLarge!.color),
                icon: const FaIcon(FontAwesomeIcons.plus, size: 18),
                label: Text(s.menu_add_meal),
                onPressed: () => _addMeal(plan, day),
              ),
          ],
        ),
      ),
    );
  }

  Widget _mealBlock(BuildContext context, MealPlan plan, PlannedMeal meal, bool canWrite) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(mealLabel(context, meal),
                    style: textStyle.copyWith(fontWeight: FontWeight.bold)),
              ),
              // the meal's own diets (the menu's are shown on top)
              if (!DietConstraints.ofMeal(meal).isEmpty) ...[
                DietIconsRow(constraints: DietConstraints.ofMeal(meal), color: textStyle.color),
                const SizedBox(width: 8),
              ],
              FaIcon(FontAwesomeIcons.users, size: 16, color: textStyle.color),
              const SizedBox(width: 4),
              Text('${meal.guests}', style: textStyle),
              if (canWrite)
                PopupMenuButton<String>(
                  onSelected: (a) => a == 'edit' ? _editMeal(plan, meal) : _deleteMeal(plan, meal),
                  itemBuilder: (_) => [
                    iconMenuItem(context, value: 'edit', label: s.menu_edit_meal, icon: FontAwesomeIcons.penToSquare),
                    iconMenuItem(context, value: 'delete', label: s.menu_delete_meal, icon: FontAwesomeIcons.trashCan),
                  ],
                ),
            ],
          ),
          for (final (course, dishes) in dishesByCourse(s, meal.dishes)) ...[
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Text(course, style: theme.textTheme.bodySmall),
            ),
            for (final dish in dishes) _dishTile(context, plan, meal, dish, canWrite),
          ],
          if (canWrite)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: textStyle.color, visualDensity: VisualDensity.compact),
                icon: const FaIcon(FontAwesomeIcons.utensils, size: 16),
                label: Text(s.menu_add_dish),
                onPressed: () => _addDish(plan, meal),
              ),
            ),
        ],
      ),
    );
  }
  /// True when the recipe's book is on this device (the user has access to it).
  bool _canAccess(PlannedDish dish) {
    final Recipe? recipe = _localMgr.getRecipe(dish.recipeId);
    return recipe != null && _localMgr.findBookForRecipe(recipe.id) != null;
  }

  /// A dish whose recipe is not accessible is shown disabled, with a lock;
  /// it can only be removed from the menu.
  Widget _dishTile(BuildContext context, MealPlan plan, PlannedMeal meal, PlannedDish dish, bool canWrite) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final bool accessible = _canAccess(dish);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final Color color = accessible ? textStyle.color! : theme.disabledColor;
    final Recipe? recipe = accessible ? _localMgr.getRecipe(dish.recipeId) : null;
    final String? quantityLabel = recipe == null || recipe.servesPersons
        ? null
        : '${dish.quantity > 0 ? dish.quantity : recipe.quantity} ${recipe.quantityType}';
    // ingredients breaking the menu's or the meal's diets (a hint, see DietChecker)
    final List<DietViolation> violations =
        recipe == null ? const [] : DietChecker.checkRecipe(recipe, DietConstraints.effective(plan, meal));

    return ListTile(
      contentPadding: const EdgeInsets.only(left: 8),
      // first image, as in the recipe list (the PDF export stays without images)
      leading: Opacity(
        opacity: accessible ? 1 : .4,
        child: RecipeAvatar(recipe: _localMgr.getRecipe(dish.recipeId), radius: 22),
      ),
      title: Text(dish.recipeName, style: textStyle.copyWith(color: color)),
      subtitle: (dish.hasWine || quantityLabel != null || violations.isNotEmpty)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (violations.isNotEmpty) DietWarning(violations: violations),
                // own quantity of a dish not counted in persons ("2 tartes"), tap to change
                if (quantityLabel != null)
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: canWrite ? () => _changeQuantity(plan, meal, dish, recipe!) : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FaIcon(FontAwesomeIcons.hashtag, size: 12, color: textStyle.color),
                          const SizedBox(width: 6),
                          Text(quantityLabel),
                          if (canWrite) ...[
                            const SizedBox(width: 6),
                            FaIcon(FontAwesomeIcons.pen, size: 10, color: textStyle.color),
                          ],
                        ],
                      ),
                    ),
                  ),
                // chosen wine (from the cellar of the member who chose it)
                if (dish.hasWine)
                  Row(
                    children: [
                      FaIcon(FontAwesomeIcons.wineBottle, size: 13, color: WineColors.of(WinePairing.normalizeColor(dish.wineColor))),
                      const SizedBox(width: 6),
                      Expanded(child: Text(dish.wineLabel, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
              ],
            )
          : null,
      onTap: () => accessible ? _openRecipe(dish) : _onLockedDish(plan, dish),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!accessible) FaIcon(FontAwesomeIcons.lock, size: 14, color: color),
          if (canWrite)
            PopupMenuButton<String>(
              onSelected: (a) => switch (a) {
                'course' => _changeCourse(plan, meal, dish),
                'wine' => _chooseWine(plan, meal, dish),
                'remove_wine' => _setWine(plan, meal, dish, null),
                _ => _removeDish(plan, meal, dish),
              },
              itemBuilder: (_) => [
                if (accessible)
                  iconMenuItem(context, value: 'course', label: s.menu_course_custom, icon: FontAwesomeIcons.tag),
                // a wine needs the user's cellar
                if (accessible && WinePairing.cellarWines.isNotEmpty)
                  iconMenuItem(context, value: 'wine', label: dish.hasWine ? s.menu_wine_change : s.menu_wine_choose,
                      icon: FontAwesomeIcons.wineGlass),
                if (dish.hasWine)
                  iconMenuItem(context, value: 'remove_wine', label: s.menu_wine_remove, icon: FontAwesomeIcons.wineGlassEmpty),
                iconMenuItem(context, value: 'remove', label: s.menu_remove_dish, icon: FontAwesomeIcons.xmark),
              ],
            )
          else if (!accessible)
            const SizedBox(width: 16),
        ],
      ),
    );
  }

  /// Tap on a dish whose recipe is not accessible: offer to ask the book owner.
  /// The requester learns neither the book nor its owner.
  Future<void> _onLockedDish(MealPlan plan, PlannedDish dish) async {
    final s = S.of(context);
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.menu_locked_title,
      action: s.menu_request_access,
      description: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(dish.recipeName, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(s.menu_locked_description, textAlign: TextAlign.center),
        ],
      ),
    );
    if (ok != true) return;
    final String? status = await DatabaseMgr().remoteMgr.requestRecipeAccess(dish.recipeId, mealPlanId: plan.id);
    if (status == 'sent') {
      ToastNotifier().showSuccess(s.menu_access_requested);
    } else if (status == 'already_member') {
      ToastNotifier().showInfo(s.menu_access_already);
    } else if (status == 'not_found') {
      ToastNotifier().showWarning(s.deeplink_recipe_not_found);
    } else {
      ToastNotifier().showError(s.connexion_needed2);
    }
  }
}

/// Meal type (+ custom label) and guests.
class _MealDialog extends StatefulWidget {
  final PlannedMeal meal;
  final bool isNew;

  const _MealDialog({required this.meal, required this.isNew});

  @override
  State<_MealDialog> createState() => _MealDialogState();
}

class _MealDialogState extends State<_MealDialog> {
  late String _type = widget.meal.type;
  late int _guests = widget.meal.guests;
  late DietConstraints _diets = DietConstraints.ofMeal(widget.meal);
  late final TextEditingController _label = TextEditingController(text: widget.meal.customLabel);

  Future<void> _editDiets() async {
    final s = S.of(context);
    final DietConstraints? edited = await showDietEditor(
      context,
      title: s.diet_meal_title,
      help: s.diet_meal_help,
      initial: _diets,
    );
    if (edited != null) setState(() => _diets = edited);
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return AlertDialog(
      title: Text(widget.isNew ? s.menu_add_meal : s.menu_edit_meal),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: mealTypes
                  .map((t) => NeutralChoiceChip(
                        label: mealTypeLabel(s, t),
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                      ))
                  .toList(),
            ),
            if (_type == 'other')
              MyTextField(
                label: s.menu_meal_custom_label,
                textEditingController: _label,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
              ),
            const SizedBox(height: 12),
            // same quantity selector as the recipe page
            QuantitySelectorWidget(
              quantity: _guests,
              quantityType: s.menu_guests_label.toLowerCase(),
              onQuantityChanged: (v) => setState(() => _guests = v),
            ),
            const SizedBox(height: 8),
            // diets of this meal only, on top of the menu's
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: neutralTextColor(context), padding: EdgeInsets.zero),
              icon: const FaIcon(FontAwesomeIcons.carrot, size: 16),
              label: Text(_diets.isEmpty ? s.diet_meal_title : '${s.diet_meal_title} (${_diets.length})'),
              onPressed: _editDiets,
            ),
            if (!_diets.isEmpty) DietChips(constraints: _diets),
          ],
        ),
      ),
      actions: [
        TextButton(style: neutralTextButtonStyle(context), onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        ElevatedButton(
          onPressed: () => Navigator.pop(
            context,
            widget.meal
              ..type = _type
              ..customLabel = _type == 'other' ? _label.text.trim() : ''
              ..guests = _guests
              ..diets = [..._diets.diets]
              ..excludedIngredients = [..._diets.excluded],
          ),
          child: Text(s.common_save),
        ),
      ],
    );
  }
}

/// Course of a dish. Saved on the recipe tag when the user can edit its book.
class _CourseDialog extends StatefulWidget {
  final String course;
  final String customCourse;
  final bool canTag;

  const _CourseDialog({required this.course, required this.customCourse, required this.canTag});

  @override
  State<_CourseDialog> createState() => _CourseDialogState();
}

class _CourseDialogState extends State<_CourseDialog> {
  late String _course = widget.course;
  late final TextEditingController _custom = TextEditingController(text: widget.customCourse);

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(s.menu_course_custom),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: courses
                .map((c) => NeutralChoiceChip(
                      label: courseTypeLabel(s, c),
                      selected: _course == c,
                      onSelected: (_) => setState(() => _course = c),
                    ))
                .toList(),
          ),
          if (_course == 'other')
            MyTextField(
              label: s.menu_course_custom,
              textEditingController: _custom,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
            ),
          const SizedBox(height: 12),
          Text(
            widget.canTag ? s.menu_course_saved_on_recipe : s.menu_course_menu_only,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(style: neutralTextButtonStyle(context), onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, (_course, _course == 'other' ? _custom.text.trim() : '')),
          child: Text(s.common_save),
        ),
      ],
    );
  }
}

/// Wanted quantity of a dish counted in its recipe's own unit ("2 tartes").
class _DishQuantityDialog extends StatefulWidget {
  final String dishName;
  final int quantity;
  final String quantityType;

  const _DishQuantityDialog({required this.dishName, required this.quantity, required this.quantityType});

  @override
  State<_DishQuantityDialog> createState() => _DishQuantityDialogState();
}

class _DishQuantityDialogState extends State<_DishQuantityDialog> {
  late int _quantity = widget.quantity;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(widget.dishName),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.menu_dish_quantity_help, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          QuantitySelectorWidget(
            quantity: _quantity,
            quantityType: widget.quantityType,
            onQuantityChanged: (v) => setState(() => _quantity = v),
          ),
        ],
      ),
      actions: [
        TextButton(style: neutralTextButtonStyle(context), onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        ElevatedButton(onPressed: () => Navigator.pop(context, _quantity), child: Text(s.common_save)),
      ],
    );
  }
}
