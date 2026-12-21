import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../utilities/recipe_import_parser.dart';
import '../../utilities/string_functions.dart';
import '../core_widgets/my_text_field.dart';

/// How a recipe ingredient line (web import, copy to another book) is mapped
/// to the ingredients of the destination book.
enum IngredientResolution { unresolved, matched, create, ignored }

/// Picks a book ingredient for a line: an existing one, a new one (created
/// explicitly) or none (line ignored).
Future<(IngredientResolution, BookIngredient?, String)?> showIngredientPicker(
  BuildContext context, {
  required String initialSearch,
  required List<BookIngredient> bookIngredients,
}) {
  return showModalBottomSheet<(IngredientResolution, BookIngredient?, String)>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).cardColor,
    builder: (_) => _IngredientPicker(initialSearch: initialSearch, bookIngredients: bookIngredients),
  );
}

/// Bottom sheet: pick an existing book ingredient, create one explicitly, or ignore the line.
class _IngredientPicker extends StatefulWidget {
  final String initialSearch;
  final List<BookIngredient> bookIngredients;

  const _IngredientPicker({required this.initialSearch, required this.bookIngredients});

  @override
  State<_IngredientPicker> createState() => _IngredientPickerState();
}

class _IngredientPickerState extends State<_IngredientPicker> {
  late final TextEditingController _search = TextEditingController(text: widget.initialSearch);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<BookIngredient> _results() {
    final String query = RecipeImportParser.normalizeName(_search.text);
    if (query.isEmpty) return widget.bookIngredients;
    final List<BookIngredient> suggested = RecipeImportParser.suggestions(_search.text, widget.bookIngredients, max: 10);
    final List<BookIngredient> contains = widget.bookIngredients
        .where((bi) => !suggested.contains(bi) && RecipeImportParser.normalizeName(bi.name).contains(query))
        .toList();
    return [...suggested, ...contains];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final TextStyle textStyle = Theme.of(context).textTheme.bodyLarge!;
    final String name = _search.text.trim();
    final results = _results();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: MyTextField(
                label: s.search,
                icon: FontAwesomeIcons.magnifyingGlass,
                textEditingController: _search,
                autofocus: true,
                onChanged: (String _) => setState(() {}),
              ),
            ),
            if (name.isNotEmpty)
              ListTile(
                leading: const FaIcon(FontAwesomeIcons.circlePlus),
                title: Text(s.import_create(name), style: textStyle),
                onTap: () => Navigator.pop(context, (IngredientResolution.create, null, name)),
              ),
            ListTile(
              leading: const FaIcon(FontAwesomeIcons.circleMinus),
              title: Text(s.import_ignore, style: textStyle),
              onTap: () => Navigator.pop(context, (IngredientResolution.ignored, null, '')),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (_, i) => ListTile(
                  leading: const FaIcon(FontAwesomeIcons.carrot, size: 16),
                  title: Text(beautifyName(results[i].name), style: textStyle),
                  onTap: () => Navigator.pop(context, (IngredientResolution.matched, results[i], '')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
