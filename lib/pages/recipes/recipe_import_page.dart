import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/data_model.dart';
import '../../models/local_model.dart';
import '../../models/update_model.dart';
import '../../utilities/recipe_import_parser.dart';
import '../../utilities/string_functions.dart';

enum _Resolution { unresolved, matched, create, ignored }

/// Review state of one imported ingredient line.
class _LineState {
  final ParsedIngredientLine parsed;
  final TextEditingController quantity;
  String unit;
  _Resolution resolution;
  BookIngredient? match;
  String createName;

  _LineState(this.parsed, {this.match})
    : quantity = TextEditingController(text: _formatQuantity(parsed.quantity)),
      unit = parsed.unit,
      resolution = match != null ? _Resolution.matched : _Resolution.unresolved,
      createName = parsed.name;

  static String _formatQuantity(double? q) {
    if (q == null) return '';
    return q == q.roundToDouble() ? q.toInt().toString() : q.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
  }
}

/// Imports a recipe from a website URL into [bookId].
/// Pops with the new recipe id once saved.
class RecipeImportPage extends StatefulWidget {
  final String bookId;

  const RecipeImportPage({super.key, required this.bookId});

  @override
  State<RecipeImportPage> createState() => _RecipeImportPageState();
}

class _RecipeImportPageState extends State<RecipeImportPage> {
  final TextEditingController _url = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _servings = TextEditingController();
  final TextEditingController _servingsType = TextEditingController();
  final TextEditingController _prep = TextEditingController();
  final TextEditingController _cook = TextEditingController();
  final TextEditingController _wait = TextEditingController();

  Unit? _unitMgr;
  RecipeImportParser? _parser;
  ImportedRecipe? _recipe;
  List<_LineState> _lines = [];
  bool _loading = false;
  bool _saving = false;
  String? _error;

  List<BookIngredient> get _bookIngredients => DatabaseMgr().localMgr.getBookIngredients();

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_unitMgr == null) {
      _unitMgr = Unit(LocaleMgr.getLocale(context));
      _parser = RecipeImportParser(_unitMgr!);
    }
  }

  @override
  void dispose() {
    for (final c in [_url, _name, _servings, _servingsType, _prep, _cook, _wait]) {
      c.dispose();
    }
    for (final l in _lines) {
      l.quantity.dispose();
    }
    super.dispose();
  }

  // ── Fetch & parse ──────────────────────────────────────────────────

  Future<void> _analyze() async {
    final String url = _url.text.trim();
    if (url.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    final (recipe, error) = await DatabaseMgr().remoteMgr.importRecipeFromUrl(url);
    if (!mounted) return;
    if (recipe == null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }

    final bookIngredients = _bookIngredients;
    final (servings, servingsType) = RecipeImportParser.parseYield(recipe.recipeYield);
    final int prep = RecipeImportParser.isoDurationToMinutes(recipe.prepTime);
    final int cook = RecipeImportParser.isoDurationToMinutes(recipe.cookTime);
    final int total = RecipeImportParser.isoDurationToMinutes(recipe.totalTime);
    final int wait = total - prep - cook > 0 ? total - prep - cook : 0;

    setState(() {
      _recipe = recipe;
      _name.text = recipe.name;
      _servings.text = (servings ?? 2).toString();
      _servingsType.text = servingsType;
      _prep.text = prep.toString();
      _cook.text = cook.toString();
      _wait.text = wait.toString();
      _lines = recipe.ingredients.map((line) {
        final parsed = _parser!.parseLine(line);
        // exact name match only: never create ingredients without the user
        return _LineState(parsed, match: RecipeImportParser.exactMatch(parsed.name, bookIngredients));
      }).toList();
      _loading = false;
    });
  }

  String _errorMessage(String code) {
    final s = S.of(context);
    switch (code) {
      case 'offline':
        return s.import_error_offline;
      case 'invalid_url':
        return s.import_error_invalid_url;
      case 'fetch_failed':
        return s.import_error_fetch_failed;
      case 'no_recipe':
        return s.import_error_no_recipe;
      default:
        return s.import_error_server;
    }
  }

  // ── Save ───────────────────────────────────────────────────────────

  int get _unresolvedCount => _lines.where((l) => l.resolution == _Resolution.unresolved).length;

  static bool _sameUnit(String a, String b) {
    String n(String u) => u.isEmpty ? 'none' : u;
    return n(a) == n(b);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final localMgr = DatabaseMgr().localMgr;
    final densities = DensityTable();
    // ingredients created during this import, by normalized name (avoids duplicates)
    final Map<String, BookIngredient> created = {};
    final List<Ingredient> ingredients = [];

    for (final line in _lines) {
      if (line.resolution == _Resolution.ignored || line.resolution == _Resolution.unresolved) continue;
      BookIngredient bi;
      if (line.resolution == _Resolution.create) {
        final String name = line.createName.trim();
        final String key = RecipeImportParser.normalizeName(name);
        bi = created[key] ??= await localMgr.addBookIngredient(
          widget.bookId,
          name,
          line.unit,
          densities.getDensity(name),
        );
      } else {
        bi = line.match!;
      }
      ingredients.add(
        Ingredient(
          bookIngredientId: bi.id,
          // no quantity ("sel", "poivre") is stored as 0, as in the ingredient editor
          quantity: double.tryParse(line.quantity.text.replaceAll(',', '.')) ?? 0,
          unitOverride: _sameUnit(line.unit, bi.unit) ? null : line.unit,
        ),
      );
    }

    final String recipeId = await localMgr.addNewRecipe(name: _name.text.trim(), bookId: widget.bookId);
    await localMgr.updateRecipe(
      recipeId,
      RecipeUpdate(
        id: recipeId,
        preparationTime: int.tryParse(_prep.text) ?? 0,
        cookingTime: int.tryParse(_cook.text) ?? 0,
        waitingTime: int.tryParse(_wait.text) ?? 0,
        quantity: int.tryParse(_servings.text) ?? 2,
        quantityType: _servingsType.text.trim(),
        recipeIngredients: ingredients,
        steps: _recipe!.steps.map((s) => RecipeStep(step: RecipeImportParser.textToQuillJson(s))).toList(),
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, recipeId);
  }

  // ── Line resolution ────────────────────────────────────────────────

  Future<void> _resolveLine(_LineState line) async {
    final result = await showModalBottomSheet<(_Resolution, BookIngredient?, String)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      builder: (_) => _IngredientPicker(
        initialSearch: line.parsed.name,
        bookIngredients: _bookIngredients,
      ),
    );
    if (result == null) return;
    setState(() {
      line.resolution = result.$1;
      line.match = result.$2;
      if (result.$1 == _Resolution.create) line.createName = result.$3;
    });
  }

  // ── UI ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.import_title)),
      bottomNavigationBar: _recipe == null ? null : _saveBar(context),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _urlField(context),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_errorMessage(_error!), style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_recipe != null && !_loading) ..._review(context),
        ],
      ),
    );
  }

  Widget _urlField(BuildContext context) {
    final s = S.of(context);
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: s.import_url_hint,
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: IconButton(
                tooltip: s.import_paste,
                icon: const Icon(Icons.content_paste),
                onPressed: () async {
                  final data = await Clipboard.getData(Clipboard.kTextPlain);
                  if (data?.text != null) setState(() => _url.text = data!.text!.trim());
                },
              ),
            ),
            onSubmitted: (_) => _analyze(),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _loading ? null : _analyze,
          child: Text(s.import_analyze),
        ),
      ],
    );
  }

  List<Widget> _review(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;

    Widget numberField(TextEditingController c, String label, {String? suffix}) => Expanded(
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        style: textStyle,
        decoration: InputDecoration(labelText: label, suffixText: suffix, isDense: true),
      ),
    );

    return [
      const SizedBox(height: 16),
      TextField(
        controller: _name,
        style: textStyle,
        decoration: InputDecoration(labelText: s.ingredient_name),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          numberField(_servings, s.ingredient_quantity),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: TextField(
              controller: _servingsType,
              style: textStyle,
              decoration: InputDecoration(labelText: s.ingredient_quantity_type_dialog_label, isDense: true),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          numberField(_prep, s.time_widget_preparation, suffix: 'min'),
          const SizedBox(width: 12),
          numberField(_cook, s.time_widget_cooking, suffix: 'min'),
          const SizedBox(width: 12),
          numberField(_wait, s.time_widget_waiting, suffix: 'min'),
        ],
      ),
      const SizedBox(height: 24),
      Text(s.ingredient_widget_title, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      ..._lines.map((l) => _lineCard(context, l)),
      const SizedBox(height: 16),
      Card(
        margin: EdgeInsets.zero,
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(s.import_steps_count(_recipe!.steps.length), style: theme.textTheme.titleMedium),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < _recipe!.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text("${i + 1}. ${_recipe!.steps[i]}", style: textStyle),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _lineCard(BuildContext context, _LineState line) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final bool ignored = line.resolution == _Resolution.ignored;

    final (IconData icon, Color color, String label) = switch (line.resolution) {
      _Resolution.matched => (Icons.check_circle, Colors.green, beautifyName(line.match!.name)),
      _Resolution.create => (Icons.add_circle, theme.colorScheme.primary, s.import_line_new(line.createName)),
      _Resolution.ignored => (Icons.remove_circle_outline, theme.disabledColor, s.import_line_ignored),
      _Resolution.unresolved => (Icons.error, theme.colorScheme.error, s.import_line_unresolved),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // original line from the website
            Text(line.parsed.original, style: theme.textTheme.bodyMedium!.copyWith(fontStyle: FontStyle.italic)),
            if (line.parsed.unsupportedUnit != null && !ignored)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: theme.colorScheme.tertiary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        s.import_unsupported_unit(line.parsed.unsupportedUnit!),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                if (!ignored) ...[
                  SizedBox(
                    width: 64,
                    child: TextField(
                      controller: line.quantity,
                      style: textStyle,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(isDense: true, hintText: s.ingredient_quantity_edition),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: s.ingredient_unit,
                    initialValue: line.unit,
                    onSelected: (u) => setState(() => line.unit = u),
                    itemBuilder: (_) => _unitMgr!
                        .getAllUnits()
                        .map((u) => PopupMenuItem(value: u, child: Text(_unitLabel(u), style: textStyle)))
                        .toList(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_unitLabel(line.unit), style: textStyle),
                          Icon(Icons.arrow_drop_down, color: textStyle.color),
                        ],
                      ),
                    ),
                  ),
                ],
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _resolveLine(line),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      child: Row(
                        children: [
                          Icon(icon, size: 20, color: color),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(label, style: textStyle, overflow: TextOverflow.ellipsis),
                          ),
                          Icon(Icons.edit, size: 16, color: textStyle.color),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _unitLabel(String unit) => unit == 'none' || unit.isEmpty ? '—' : unit;

  Widget _saveBar(BuildContext context) {
    final s = S.of(context);
    final int remaining = _unresolvedCount;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: ElevatedButton(
          onPressed: remaining > 0 || _saving || _name.text.trim().isEmpty ? null : _save,
          child: _saving
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(remaining > 0 ? s.import_remaining(remaining) : s.import_save),
        ),
      ),
    );
  }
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
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _search,
                autofocus: true,
                style: textStyle,
                decoration: InputDecoration(
                  hintText: s.search,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            if (name.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.add_circle_outline),
                title: Text(s.import_create(name), style: textStyle),
                onTap: () => Navigator.pop(context, (_Resolution.create, null, name)),
              ),
            ListTile(
              leading: const Icon(Icons.remove_circle_outline),
              title: Text(s.import_ignore, style: textStyle),
              onTap: () => Navigator.pop(context, (_Resolution.ignored, null, '')),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (_, i) => ListTile(
                  leading: const FaIcon(FontAwesomeIcons.carrot, size: 16),
                  title: Text(beautifyName(results[i].name), style: textStyle),
                  onTap: () => Navigator.pop(context, (_Resolution.matched, results[i], '')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
