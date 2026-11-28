import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';

import '../../widgets/core_widgets/neutral_style.dart';
import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../widgets/core_widgets/search_app_bar.dart';
import '../../widgets/core_widgets/empty_state.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Picks a recipe among all the user's books. Pops with (recipe, book).
class RecipePickerPage extends StatefulWidget {
  const RecipePickerPage({super.key});

  @override
  State<RecipePickerPage> createState() => _RecipePickerPageState();
}

class _RecipePickerPageState extends State<RecipePickerPage> {
  String _search = '';
  String? _bookId = DatabaseMgr().localMgr.getCurrentBookId();

  static String _norm(String s) => removeDiacritics(s.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final List<Book> books = DatabaseMgr().localMgr.getUserBooks()
      ..sort((a, b) => _norm(a.name).compareTo(_norm(b.name)));
    if (_bookId != null && !books.any((b) => b.id == _bookId)) _bookId = null;

    final String query = _norm(_search);
    final entries = <(Recipe, Book)>[
      for (final book in books)
        if (_bookId == null || book.id == _bookId)
          for (final recipe in DatabaseMgr().localMgr.getRecipesFromBook(book.id))
            if (query.isEmpty || _norm(recipe.name).contains(query)) (recipe, book),
    ]..sort((a, b) => _norm(a.$1.name).compareTo(_norm(b.$1.name)));

    return Scaffold(
      appBar: SearchAppBar(
        myTitle: s.menu_pick_recipe,
        onSearchChanged: (v) => setState(() => _search = v),
      ),
      body: Column(
        children: [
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
            child: entries.isEmpty
                ? EmptyState(message: s.no_recipe, icon: FontAwesomeIcons.utensils)
                : ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (_, i) {
                      final (recipe, book) = entries[i];
                      return ListTile(
                        title: Text(recipe.name, style: textStyle),
                        subtitle: _bookId == null && books.length > 1 ? Text(book.name) : null,
                        onTap: () => Navigator.pop(context, (recipe, book)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
