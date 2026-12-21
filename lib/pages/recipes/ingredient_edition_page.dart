import 'package:cuicuisine/database/database_mgr.dart';
import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../models/local_model.dart';
import '../../themes/theme_mgr.dart';
import '../../utilities/recipe_links.dart';
import '../../utilities/string_functions.dart';
import '../meal_plans/recipe_picker_page.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/my_text_field.dart';
import '../../widgets/core_widgets/my_type_ahead_text_field.dart';

class IngredientEditionPage extends StatefulWidget {

  const IngredientEditionPage({super.key});

  @override
  _IngredientEditionPageState createState() => _IngredientEditionPageState();
}

class _IngredientEditionPageState extends State<IngredientEditionPage> {
  Ingredient ingredient = Ingredient(bookIngredientId: '', quantity: 0);
  BookIngredient? selectedBookIngredient;
  bool _selectingFromSuggestion = false;

  late Unit unitMgr;
  DensityTable densityTable = DensityTable();

  TextEditingController nameTextEditingController = TextEditingController();
  TextEditingController quantityTextEditingController = TextEditingController();
  TextEditingController densityTextEditingController = TextEditingController();

  bool shouldInit = true;
  bool expansionTileState = false;

  /// Recipe whose ingredient is edited: cannot be linked to itself.
  String? _recipeId;

  @override
  void initState() {
    super.initState();
    nameTextEditingController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    if (_selectingFromSuggestion) return;
    if (selectedBookIngredient != null) {
      setState(() { selectedBookIngredient = null; });
    }
    if (densityTextEditingController.text.isNotEmpty) {
      final double? currentDensity = double.tryParse(densityTextEditingController.text);
      if (currentDensity == 0) {
        final double found = densityTable.getDensity(nameTextEditingController.text.trim().toLowerCase());
        densityTextEditingController.text = found.toString();
        if (found != 0) {
          setState(() { expansionTileState = true; });
          ToastNotifier().showInfo(S.of(context).ingredient_density_updated);
        }
      }
    }
    if (nameTextEditingController.text.isEmpty) {
      densityTextEditingController.text = "0.0";
    }
    // the recipe suggestion follows the name
    if (mounted) setState(() {});
  }

  Future<void> _pickLinkedRecipe() async {
    final picked = await Navigator.of(context).push<(Recipe, Book)>(MaterialPageRoute(
      builder: (_) => RecipePickerPage(
        title: S.of(context).ingredient_pick_recipe,
        excludeRecipeId: _recipeId,
        allBooks: true,
        suggestions: RecipeLinks.suggestions(nameTextEditingController.text, excludeRecipeId: _recipeId),
      ),
    ));
    if (picked != null && mounted) setState(() => ingredient.recipeId = picked.$1.id);
  }

  /// "Linked recipe": pick / remove, and a one-tap suggestion when a recipe is
  /// named like the ingredient.
  Widget _linkedRecipeSection(BuildContext context) {
    final s = S.of(context);
    final Recipe? linked = RecipeLinks.linkedRecipe(ingredient);
    final suggestion = ingredient.recipeId == null
        ? RecipeLinks.suggestions(nameTextEditingController.text, excludeRecipeId: _recipeId).firstOrNull
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const FaIcon(FontAwesomeIcons.bookOpen, size: 18),
          title: Text(s.ingredient_linked_recipe),
          subtitle: Text(ingredient.recipeId == null
              ? s.ingredient_linked_recipe_none
              : linked?.name ?? s.ingredient_linked_recipe_locked),
          onTap: _pickLinkedRecipe,
          trailing: ingredient.recipeId == null
              ? null
              : IconButton(
                  tooltip: s.ingredient_unlink_recipe,
                  icon: const FaIcon(FontAwesomeIcons.xmark, size: 18),
                  onPressed: () => setState(() => ingredient.recipeId = null),
                ),
        ),
        if (suggestion != null)
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: ActionChip(
              avatar: const FaIcon(FontAwesomeIcons.link, size: 12),
              label: Text(s.ingredient_link_suggestion(suggestion.$1.name)),
              onPressed: () => setState(() => ingredient.recipeId = suggestion.$1.id),
            ),
          ),
      ],
    );
  }

  /// Search form of a name: no accents, no case, trimmed.
  static String _normalize(String s) => removeDiacritics(s).toLowerCase().trim();

  void _linkBookIngredient(BookIngredient bi) {
    setState(() {
      selectedBookIngredient = bi;
      ingredient.bookIngredientId = bi.id;
      ingredient.unitOverride = null;
      ingredient.densityOverride = null;
    });
    densityTextEditingController.text = bi.density.toString();
  }

  Future<void> _createAndLinkBookIngredient() async {
    final String name = nameTextEditingController.text.trim();
    if (name.isEmpty) return;
    final String unit = ingredient.unitOverride ?? 'none';
    final double density = double.tryParse(densityTextEditingController.text) ?? 0.0;
    final String bookId = DatabaseMgr().localMgr.getCurrentBookId()!;
    final BookIngredient newBi = await DatabaseMgr().localMgr.addBookIngredient(bookId, name, unit, density);
    setState(() {
      selectedBookIngredient = newBi;
      ingredient.unitOverride = null;
      ingredient.densityOverride = null;
    });
  }

  void _resetOverrides() {
    setState(() {
      ingredient.unitOverride = null;
      ingredient.densityOverride = null;
    });
    if (selectedBookIngredient != null) {
      densityTextEditingController.text = selectedBookIngredient!.density.toString();
    }
  }

  @override
  void dispose() {
    nameTextEditingController.dispose();
    quantityTextEditingController.dispose();
    densityTextEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routeArgs = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    final bool isNew = routeArgs['isNew'];
    final String locale = routeArgs['locale'];
    _recipeId = routeArgs['recipeId'] as String?;
    if (!isNew) ingredient = routeArgs['ingredient']!;

    if (shouldInit) {
      if (!isNew) {
        selectedBookIngredient = DatabaseMgr().localMgr.getBookIngredient(ingredient.bookIngredientId);
      }
      // suppress listener during init to avoid setState-inside-build
      _selectingFromSuggestion = true;
      nameTextEditingController.text = ingredient.getName();
      quantityTextEditingController.text = (ingredient.quantity ?? 0).toString();
      densityTextEditingController.text = ingredient.getDensity().toString();
      _selectingFromSuggestion = false;
      setState(() { unitMgr = Unit(locale); });
      shouldInit = false;
    }

    final bool hasOverrides = (ingredient.unitOverride != null && ingredient.unitOverride!.isNotEmpty) ||
        (ingredient.densityOverride != null && ingredient.densityOverride != 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? S.of(context).new_ingredient_title : S.of(context).ingredient_edition_title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: Container(
        width: MediaQuery.of(context).size.width,
        margin: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name field + link indicator
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: MyTypeAheadTextField(
                    label: S.of(context).ingredient_name,
                    textEditingController: nameTextEditingController,
                    // suggestions are book ingredient ids: shown and filled in with their real name
                    itemBuilder: (context, suggestion) {
                      if (suggestion == '__create__') {
                        return ListTile(
                          leading: const FaIcon(FontAwesomeIcons.plus, size: 14),
                          title: Text(S.of(context).ingredient_create_new_book_ingredient),
                        );
                      }
                      final BookIngredient? bi = DatabaseMgr().localMgr.getBookIngredient(suggestion as String);
                      return ListTile(title: Text(beautifyName(bi?.name ?? '')));
                    },
                    suggestionsCallback: (String pattern) {
                      // accents and case ignored on both sides: "creme" finds "Crème fraîche"
                      final String query = _normalize(pattern);
                      if (query.isEmpty) return [];
                      final matches = DatabaseMgr().localMgr.getBookIngredients()
                          .where((bi) => _normalize(bi.name).contains(query))
                          .toList()
                        // names starting with the search first, then alphabetical
                        ..sort((a, b) {
                          final int byStart = (_normalize(a.name).startsWith(query) ? 0 : 1)
                              .compareTo(_normalize(b.name).startsWith(query) ? 0 : 1);
                          return byStart != 0 ? byStart : _normalize(a.name).compareTo(_normalize(b.name));
                        });
                      return [...matches.map((bi) => bi.id), '__create__'];
                    },
                    onSuggestionSelected: (String suggestion) {
                      if (suggestion == '__create__') {
                        _createAndLinkBookIngredient();
                        setState(() {});
                        return;
                      }
                      final BookIngredient? bi = DatabaseMgr().localMgr.getBookIngredient(suggestion);
                      if (bi == null) return;
                      _selectingFromSuggestion = true;
                      nameTextEditingController.text = bi.name;
                      _selectingFromSuggestion = false;
                      _linkBookIngredient(bi);
                    },
                  ),
                ),
                if (selectedBookIngredient != null) ...[
                  FaIcon(FontAwesomeIcons.link, size: 16, color: ThemeMgr.getTheme(context)!.primaryColor),
                  IconButton(
                    tooltip: S.of(context).ingredient_edit_book_ingredient,
                    icon: const FaIcon(FontAwesomeIcons.pen, size: 14),
                    onPressed: () async {
                      final result = await Navigator.pushNamed(
                        context,
                        '${ModalRoute.of(context)!.settings.name!}/book_ingredient',
                        arguments: {
                          'bookIngredient': selectedBookIngredient!,
                          'bookId': DatabaseMgr().localMgr.getCurrentBookId()!,
                          'locale': locale,
                        },
                      );
                      if (result != null && result is BookIngredient) {
                        setState(() { selectedBookIngredient = result; });
                        _selectingFromSuggestion = true;
                        nameTextEditingController.text = result.name;
                        _selectingFromSuggestion = false;
                        if (ingredient.densityOverride == null) {
                          densityTextEditingController.text = result.density.toString();
                        }
                      }
                    },
                  ),
                ],
              ],
            ),

            // Quantity + unit picker
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: MyTextField(
                    textEditingController: quantityTextEditingController,
                    label: S.of(context).ingredient_quantity,
                    keyboardType: TextInputType.number,
                    suffixText: ingredient.getUnit() != 'none' ? ingredient.getUnit() : null,
                  ),
                ),
                PopupMenuButton(
                  icon: const FaIcon(FontAwesomeIcons.scaleBalanced, size: 20),
                  itemBuilder: (context) => List<PopupMenuItem>.generate(
                    unitMgr.getAllUnits().length,
                    (unitIndex) => PopupMenuItem(
                      child: Text(unitMgr.getAllUnits()[unitIndex], style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge),
                      onTap: () {
                        setState(() {
                          ingredient.unitOverride = unitMgr.getAllUnits()[unitIndex];
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),

            // Reset overrides button (visible only when overrides are set)
            if (hasOverrides)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: TextButton.icon(
                  onPressed: _resetOverrides,
                  icon: const FaIcon(FontAwesomeIcons.arrowRotateLeft, size: 14),
                  label: Text(S.of(context).ingredient_reset_overrides),
                ),
              ),

            const Divider(),

            // Recipe this ingredient is made with ("pâte brisée")
            _linkedRecipeSection(context),

            const Divider(),

            // Advanced section (density)
            Theme(
              data: ThemeMgr.getTheme(context)!.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: UniqueKey(),
                initiallyExpanded: expansionTileState,
                onExpansionChanged: (bool state) { expansionTileState = state; },
                title: Text(S.of(context).ingredient_advanced),
                collapsedTextColor: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color,
                textColor: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color,
                iconColor: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color,
                collapsedIconColor: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: MyTextField(
                      textEditingController: densityTextEditingController,
                      label: S.of(context).ingredient_density,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: Text(S.of(context).recipe_edition_update),
        onPressed: nameTextEditingController.text.isNotEmpty ? () async {
          if (selectedBookIngredient == null) {
            final String pattern = _normalize(nameTextEditingController.text);
            try {
              selectedBookIngredient = DatabaseMgr().localMgr.getBookIngredients().firstWhere(
                (bi) => _normalize(bi.name) == pattern,
              );
            } on StateError {
              ToastNotifier().showError(S.of(context).ingredient_select_or_create);
              return;
            }
          }
          ingredient.bookIngredientId = selectedBookIngredient!.id;
          ingredient.quantity = double.tryParse(quantityTextEditingController.text.replaceAll(',', '.')) ?? 0;
          final double density = double.tryParse(densityTextEditingController.text) ?? 0;
          ingredient.densityOverride = density != selectedBookIngredient!.density ? density : null;
          Navigator.pop(context, ingredient);
        } : null,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
