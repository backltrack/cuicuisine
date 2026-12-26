import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';

import '../../widgets/core_widgets/neutral_style.dart';
import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../widgets/core_widgets/search_app_bar.dart';
import '../../widgets/core_widgets/empty_state.dart';
import '../../utilities/diet_constraints.dart';
import '../../widgets/meal_plan_widgets/diet_widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Picks a recipe among all the user's books. Pops with (recipe, book).
class RecipePickerPage extends StatefulWidget {
  /// Default: "pick a recipe" of a menu.
  final String? title;
  /// Not proposed (the recipe being edited).
  final String? excludeRecipeId;
  /// Shown first, under "Suggestions" (e.g. recipes named like an ingredient).
  final List<(Recipe, Book)> suggestions;
  /// Start on all the books instead of the current one.
  final bool allBooks;
  /// Diets of the meal: recipes that break them are flagged (still proposed).
  final DietConstraints diets;

  const RecipePickerPage({
    super.key,
    this.title,
    this.excludeRecipeId,
    this.suggestions = const [],
    this.allBooks = false,
    this.diets = const DietConstraints(),
  });

  @override
  State<RecipePickerPage> createState() => _RecipePickerPageState();
}

class _RecipePickerPageState extends State<RecipePickerPage> {
  String _search = '';
  late String? _bookId = widget.allBooks ? null : DatabaseMgr().localMgr.getCurrentBookId();

  static String _norm(String s) => removeDiacritics(s.toLowerCase());

  /// book ingredient id → name, built once (checking every recipe of every book)
  late final Map<String, String> _ingredientNames =
      widget.diets.isEmpty ? const {} : DietChecker.ingredientNames();
  final Map<String, List<DietViolation>> _violations = {};

  List<DietViolation> _violationsOf(Recipe recipe) => widget.diets.isEmpty
      ? const []
      : _violations.putIfAbsent(
          recipe.id, () => DietChecker.checkRecipe(recipe, widget.diets, names: _ingredientNames));

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final List<Book> books = DatabaseMgr().localMgr.getUserBooks()
      ..sort((a, b) => _norm(a.name).compareTo(_norm(b.name)));
    if (_bookId != null && !books.any((b) => b.id == _bookId)) _bookId = null;

    final String query = _norm(_search);
    final entries = <(Recipe, Book)>[
      for (final book in books)
        if (_bookId == null || book.id == _bookId)
          for (final recipe in DatabaseMgr().localMgr.getRecipesFromBook(book.id))
            if (recipe.id != widget.excludeRecipeId && (query.isEmpty || _norm(recipe.name).contains(query))) (recipe, book),
    ]..sort((a, b) => _norm(a.$1.name).compareTo(_norm(b.$1.name)));
    // suggestions: only before searching / filtering
    final suggestions = query.isEmpty && _bookId == null ? widget.suggestions : const <(Recipe, Book)>[];
    final Set<String> suggested = {for (final e in suggestions) e.$1.id};
    final rows = <Widget>[
      if (suggestions.isNotEmpty) ...[
        _header(context, s.ingredient_recipe_suggestions),
        for (final e in suggestions) _tile(context, e, showBook: books.length > 1),
        const Divider(),
      ],
      for (final e in entries)
        if (!suggested.contains(e.$1.id)) _tile(context, e, showBook: _bookId == null && books.length > 1),
    ];

    return Scaffold(
      appBar: SearchAppBar(
        myTitle: widget.title ?? s.menu_pick_recipe,
        onSearchChanged: (v) => setState(() => _search = v),
      ),
      body: Column(
        children: [
          // the meal's diets, reminded above the recipes they flag
          if (!widget.diets.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Align(alignment: Alignment.centerLeft, child: DietChips(constraints: widget.diets)),
            ),
          if (books.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  for (final book in [null, ...books])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: NeutralChoiceChip(
                        label: book?.name ?? s.menu_all_books,
                        selected: _bookId == book?.id,
                        onSelected: (_) => setState(() => _bookId = book?.id),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: rows.isEmpty
                ? EmptyState(message: s.no_recipe, icon: FontAwesomeIcons.utensils)
                : ListView(children: rows),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
      );

  Widget _tile(BuildContext context, (Recipe, Book) entry, {required bool showBook}) {
    final (recipe, book) = entry;
    final List<DietViolation> violations = _violationsOf(recipe);
    return ListTile(
      title: Text(recipe.name, style: Theme.of(context).textTheme.bodyLarge),
      subtitle: showBook || violations.isNotEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showBook) Text(book.name),
                if (violations.isNotEmpty) DietWarning(violations: violations),
              ],
            )
          : null,
      onTap: () => Navigator.pop(context, (recipe, book)),
    );
  }
}
