import 'package:diacritic/diacritic.dart';
import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../widgets/core_widgets/my_text_field.dart';
import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../models/recipe_filter.dart';
import '../../utilities/string_functions.dart';
import '../../utilities/time_functions.dart';
import '../../widgets/recipe_widgets/recipe_toolbar.dart';
import '../../widgets/core_widgets/neutral_style.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../database/database_mgr.dart';

/// Full-screen filter editor working on a draft copy of [filter].
/// Pops with the draft when applied, with null when cancelled.
class FilterPage extends StatefulWidget {
  final RecipeFilter filter;
  final List<String> bookIngredients;
  final List<Tag> bookTags;

  /// Number of recipes matching the given filter (search included).
  final int Function(RecipeFilter) countMatches;

  const FilterPage({
    super.key,
    required this.filter,
    required this.bookIngredients,
    required this.bookTags,
    required this.countMatches,
  });

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late final RecipeFilter _draft = widget.filter.copy();
  String _ingredientSearch = "";
  /// remembered between uses (device setting)
  bool _advanced = DatabaseMgr().localMgr.loadAdvancedFilters();
  @override
  void initState() {
    super.initState();
    // the basic mode cannot show OR / NOT: open in advanced mode
    if (_draft.complexCount > 0) _advanced = true;
  }

  Future<void> _setAdvanced(bool advanced) async {
    if (!advanced && _draft.complexCount > 0) {
      final s = S.of(context);
      final bool? ok = await showAlertDialog(
        context: context,
        destructive: true,
        title: s.filter_basic_confirm_title,
        action: s.common_continue,
        description: Text(s.filter_basic_confirm(_draft.complexCount), textAlign: TextAlign.center),
      );
      if (ok != true || !mounted) return;
      _draft.keepSimpleOnly();
    }
    if (!advanced) _draft.dropEmptyConditions();
    setState(() => _advanced = advanced);
    await DatabaseMgr().localMgr.saveAdvancedFilters(advanced);
  }

  /// Items of a condition, picked among the book's tags and ingredients.
  Future<List<FilterItem>?> _pickItems(List<FilterItem> initial) => Navigator.of(context).push<List<FilterItem>>(
        MaterialPageRoute(
          builder: (_) => _FilterItemsPicker(
            initial: initial,
            bookTags: widget.bookTags,
            bookIngredients: widget.bookIngredients,
          ),
        ),
      );

  Future<void> _newCondition() async {
    final List<FilterItem>? items = await _pickItems(const []);
    if (items != null && items.isNotEmpty) _draft.addCondition(FilterCondition(items: items));
  }

  Future<void> _editItems(FilterCondition condition) async {
    final List<FilterItem>? items = await _pickItems(condition.items);
    if (items != null) _draft.setItems(condition, items);
  }


  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) {
        final s = S.of(context);
        final theme = Theme.of(context);
        final TextStyle textStyle = theme.textTheme.bodyLarge!;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const FaIcon(FontAwesomeIcons.xmark),
              tooltip: s.cancel,
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(s.filter_button),
            actions: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: theme.appBarTheme.titleTextStyle?.color,
                ),
                onPressed: _draft.isEmpty ? null : _draft.reset,
                child: Text(s.filter_reset),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textStyle.color,
                        side: BorderSide(color: textStyle.color!),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(s.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, _draft.copy()..dropEmptyConditions(notify: false)),
                      child: Text(
                        s.filter_show_results(widget.countMatches(_draft)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              // ── Active filters ─────────────────────────────────────
              _sectionTitle(context, s.filter_active),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _draft.isEmpty
                    ? Text(s.filter_none_active, style: textStyle)
                    : ActiveFilterChips(filter: _draft),
              ),
              const Divider(height: 32),

              // ── Basic (AND) / advanced (conditions with OR / NOT) ──
              SwitchListTile(
                secondary: const FaIcon(FontAwesomeIcons.sliders, size: 20),
                title: Text(s.filter_advanced, style: textStyle),
                subtitle: _advanced ? Text(s.filter_advanced_help) : null,
                value: _advanced,
                onChanged: _setAdvanced,
              ),
              const Divider(height: 32),

              // ── Favorites ──────────────────────────────────────────
              SwitchListTile(
                secondary: const FaIcon(FontAwesomeIcons.star, size: 20),
                title: Text(s.filter_fav_only, style: textStyle),
                value: _draft.favoritesOnly,
                onChanged: (v) => _draft.favoritesOnly = v,
              ),
              const Divider(height: 32),

              // ── Time ───────────────────────────────────────────────
              _sectionTitle(
                context,
                s.filter_time,
                icon: FontAwesomeIcons.clock,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: true,
                          label: Text(s.filter_time_less),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text(s.filter_time_more),
                        ),
                      ],
                      selected: {_draft.isTimeMax},
                      onSelectionChanged: (sel) => _draft.isTimeMax = sel.first,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: textStyle.color,
                          ),
                          onPressed: _pickTime,
                          child: Text(
                            _draft.time == 0
                                ? "--:--"
                                : minutesToTime(_draft.time),
                          ),
                        ),
                        if (_draft.time > 0)
                          IconButton(
                            icon: const FaIcon(FontAwesomeIcons.xmark),
                            onPressed: () => _draft.time = 0,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 32),

              if (_advanced) ..._conditionCards(context) else ...[
              // ── Tags (one collapsible block per category) ──────────
              _sectionTitle(
                context,
                s.filter_tags,
                icon: FontAwesomeIcons.hashtag,
              ),
              ..._tagSections(context),
              const Divider(height: 32),

              // ── Ingredients (collapsible) ──────────────────────────
              _collapsible(
                context,
                title: s.filter_ingredients,
                icon: FontAwesomeIcons.carrot,
                selectedCount: _draft.conditions.where((c) => c.isSimple && !c.items.first.isTag).length,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: MyTextField(
                      label: s.search,
                      icon: FontAwesomeIcons.magnifyingGlass,
                      onChanged: (String v) => setState(() => _ingredientSearch = v),
                    ),
                  ),
                  _chipWrap(
                    _sortedIngredients(widget.bookIngredients, _ingredientSearch)
                        .map(
                          (ing) => NeutralFilterChip(
                            label: beautifyName(ing),
                            selected: _draft.hasIngredient(ing),
                            onSelected: (_) => _draft.toggleIngredient(ing),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickTime() async {
    final Duration? picked = await showDurationPicker(
      context: context,
      initialTime: Duration(minutes: _draft.time > 0 ? _draft.time : 30),
    );
    if (picked != null) _draft.time = picked.inMinutes;
  }

  // Tags grouped by category, empty category ("Other") last.
  List<Widget> _tagSections(BuildContext context) => [
    for (final (category, tags) in _tagsByCategory(widget.bookTags))
      _collapsible(
        context,
        title: _categoryLabel(context, category),
        selectedCount: tags.where(_draft.hasTag).length,
        children: [
          _chipWrap(
            tags
                .map(
                  (tag) => NeutralFilterChip(
                    label: tag.name,
                    selected: _draft.hasTag(tag),
                    onSelected: (_) => _draft.toggleTag(tag),
                  ),
                )
                .toList(),
          ),
        ],
      ),
  ];

  /// Advanced mode: the conditions, joined by AND.
  List<Widget> _conditionCards(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final Color text = theme.textTheme.bodyLarge!.color!;
    final conditions = _draft.conditions;
    return [
      _sectionTitle(context, s.filter_conditions, icon: FontAwesomeIcons.filter),
      for (int i = 0; i < conditions.length; i++) ...[
        if (i > 0)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(s.filter_and, style: theme.textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold)),
            ),
          ),
        _conditionCard(context, conditions[i], text),
      ],
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: text),
          icon: const FaIcon(FontAwesomeIcons.plus, size: 16),
          label: Text(s.filter_add_condition),
          onPressed: _newCondition,
        ),
      ),
    ];
  }

  Widget _conditionCard(BuildContext context, FilterCondition condition, Color text) {
    final s = S.of(context);
    return NeutralCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: false, label: Text(s.filter_any_of)),
                        ButtonSegment(value: true, label: Text(s.filter_none_of)),
                      ],
                      selected: {condition.exclude},
                      onSelectionChanged: (sel) => _draft.setExclude(condition, sel.first),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.remove_button,
                  icon: FaIcon(FontAwesomeIcons.xmark, size: 18, color: text),
                  onPressed: () => _draft.removeCondition(condition),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (condition.items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(s.filter_condition_empty, style: Theme.of(context).textTheme.bodySmall),
              ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final item in condition.items)
                  InputChip(
                    avatar: FaIcon(item.isTag ? FontAwesomeIcons.hashtag : FontAwesomeIcons.carrot, size: 14),
                    label: Text(filterItemLabel(item)),
                    visualDensity: VisualDensity.compact,
                    onDeleted: () => _draft.removeItem(condition, item),
                  ),
                ActionChip(
                  avatar: FaIcon(FontAwesomeIcons.plus, size: 14, color: text),
                  label: Text(s.filter_add_items),
                  labelStyle: TextStyle(color: text),
                  side: BorderSide(color: text.withValues(alpha: .25)),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _editItems(condition),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared by the filter page and the items picker ───────────────────

String _norm(String s) => removeDiacritics(s.toLowerCase());

/// Tags by category, categories sorted, empty category ("Other") last.
List<(String, List<Tag>)> _tagsByCategory(List<Tag> tags) {
  final Map<String, List<Tag>> byCategory = {};
  for (final tag in tags) {
    (byCategory[tag.category] ??= []).add(tag);
  }
  final categories = byCategory.keys.toList()
    ..sort((a, b) {
      if (a.isEmpty) return 1;
      if (b.isEmpty) return -1;
      return _norm(a).compareTo(_norm(b));
    });
  return [
    for (final c in categories) (c, byCategory[c]!..sort((a, b) => _norm(a.name).compareTo(_norm(b.name)))),
  ];
}

String _categoryLabel(BuildContext context, String category) =>
    category.isEmpty ? S.of(context).tag_category_other : beautifyName(category);

/// Ingredient names matching [search], sorted.
List<String> _sortedIngredients(List<String> ingredients, String search) {
  final String query = _norm(search);
  return ingredients
      .where((ing) => ing.trim().isNotEmpty)
      .where((ing) => query.isEmpty || _norm(ing).contains(query))
      .toList()
    ..sort((a, b) => _norm(a).compareTo(_norm(b)));
}

/// Collapsed by default; expanded at start if it holds a selected item.
Widget _collapsible(
  BuildContext context, {
  required String title,
  IconData? icon,
  required int selectedCount,
  required List<Widget> children,
}) {
  final theme = Theme.of(context);
  final TextStyle textStyle = theme.textTheme.bodyLarge!;
  return ExpansionTile(
    key: ValueKey("filter_$title"),
    initiallyExpanded: selectedCount > 0,
    shape: const Border(),
    collapsedShape: const Border(),
    iconColor: textStyle.color,
    collapsedIconColor: textStyle.color,
    textColor: textStyle.color,
    collapsedTextColor: textStyle.color,
    leading: icon != null
        ? FaIcon(icon, size: 18, color: textStyle.color)
        : null,
    title: Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: icon != null ? theme.textTheme.displayMedium : textStyle,
          ),
        ),
        if (selectedCount > 0) ...[
          const SizedBox(width: 8),
          Badge(
            backgroundColor: theme.colorScheme.primary,
            label: Text('$selectedCount'),
          ),
        ],
      ],
    ),
    childrenPadding: const EdgeInsets.only(bottom: 8),
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    children: children,
  );
}

Widget _chipWrap(List<Widget> chips) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Wrap(spacing: 6, runSpacing: 6, children: chips),
  );
}

Widget _sectionTitle(BuildContext context, String title, {IconData? icon}) {
  final theme = Theme.of(context);
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Row(
      children: [
        if (icon != null) ...[
          FaIcon(icon, size: 18, color: theme.textTheme.bodyLarge!.color),
          const SizedBox(width: 10),
        ],
        Text(title, style: theme.textTheme.displayMedium),
      ],
    ),
  );
}

/// Picks the items of a condition (tags and ingredients, mixed). Pops with
/// the selection in the order it was made, null when cancelled.
class _FilterItemsPicker extends StatefulWidget {
  final List<FilterItem> initial;
  final List<Tag> bookTags;
  final List<String> bookIngredients;

  const _FilterItemsPicker({required this.initial, required this.bookTags, required this.bookIngredients});

  @override
  State<_FilterItemsPicker> createState() => _FilterItemsPickerState();
}

class _FilterItemsPickerState extends State<_FilterItemsPicker> {
  late final List<FilterItem> _selected = [...widget.initial];
  String _ingredientSearch = '';

  bool _has(FilterItem item) => _selected.contains(item);

  void _toggle(FilterItem item) => setState(() => _has(item) ? _selected.remove(item) : _selected.add(item));

  /// Adds every tag of the category, or removes them all when all are in.
  void _toggleCategory(List<Tag> tags) {
    final items = tags.map(FilterItem.tag).toList();
    setState(() {
      if (items.every(_has)) {
        _selected.removeWhere(items.contains);
      } else {
        _selected.addAll(items.where((i) => !_has(i)));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final Color text = Theme.of(context).textTheme.bodyLarge!.color!;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const FaIcon(FontAwesomeIcons.xmark),
          tooltip: s.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(s.filter_pick_items),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context, [..._selected]),
            child: Text(s.filter_items_validate(_selected.length)),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _sectionTitle(context, s.filter_tags, icon: FontAwesomeIcons.hashtag),
          for (final (category, tags) in _tagsByCategory(widget.bookTags))
            _collapsible(
              context,
              title: _categoryLabel(context, category),
              selectedCount: tags.where((t) => _has(FilterItem.tag(t))).length,
              children: [
                _chipWrap([
                  // "any dish course": the whole category in one go
                  ActionChip(
                    avatar: FaIcon(FontAwesomeIcons.layerGroup, size: 14, color: text),
                    label: Text(s.filter_whole_category),
                    labelStyle: TextStyle(color: text, fontStyle: FontStyle.italic),
                    side: BorderSide(color: text.withValues(alpha: .25)),
                    onPressed: () => _toggleCategory(tags),
                  ),
                  for (final tag in tags)
                    NeutralFilterChip(
                      label: tag.name,
                      selected: _has(FilterItem.tag(tag)),
                      onSelected: (_) => _toggle(FilterItem.tag(tag)),
                    ),
                ]),
              ],
            ),
          const Divider(height: 32),
          _collapsible(
            context,
            title: s.filter_ingredients,
            icon: FontAwesomeIcons.carrot,
            selectedCount: _selected.where((i) => !i.isTag).length,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: MyTextField(
                  label: s.search,
                  icon: FontAwesomeIcons.magnifyingGlass,
                  onChanged: (String v) => setState(() => _ingredientSearch = v),
                ),
              ),
              _chipWrap([
                for (final ing in _sortedIngredients(widget.bookIngredients, _ingredientSearch))
                  NeutralFilterChip(
                    label: beautifyName(ing),
                    selected: _has(FilterItem.ingredient(ing)),
                    onSelected: (_) => _toggle(FilterItem.ingredient(ing)),
                  ),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
