import 'package:diacritic/diacritic.dart';
import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../models/recipe_filter.dart';
import '../../utilities/string_functions.dart';
import '../../utilities/time_functions.dart';
import '../../widgets/recipe_widgets/recipe_toolbar.dart';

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

  static String _norm(String s) => removeDiacritics(s.toLowerCase());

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
              icon: const Icon(Icons.close),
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
                      onPressed: () => Navigator.pop(context, _draft.copy()),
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
                            icon: const Icon(Icons.close),
                            onPressed: () => _draft.time = 0,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 32),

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
                selectedCount: _draft.ingredients.length,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: s.search,
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (v) => setState(() => _ingredientSearch = v),
                    ),
                  ),
                  _chipWrap(
                    _sortedIngredients()
                        .map(
                          (ing) => FilterChip(
                            label: Text(beautifyName(ing)),
                            selected: _draft.hasIngredient(ing),
                            onSelected: (_) => _draft.toggleIngredient(ing),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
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

  List<String> _sortedIngredients() {
    final String search = _norm(_ingredientSearch);
    return widget.bookIngredients
        .where((ing) => ing.trim().isNotEmpty)
        .where((ing) => search.isEmpty || _norm(ing).contains(search))
        .toList()
      ..sort((a, b) => _norm(a).compareTo(_norm(b)));
  }

  // Tags grouped by category, empty category ("Other") last.
  List<Widget> _tagSections(BuildContext context) {
    final Map<String, List<Tag>> byCategory = {};
    for (final tag in widget.bookTags) {
      (byCategory[tag.category] ??= []).add(tag);
    }
    final categories = byCategory.keys.toList()
      ..sort((a, b) {
        if (a.isEmpty) return 1;
        if (b.isEmpty) return -1;
        return _norm(a).compareTo(_norm(b));
      });

    return [
      for (final category in categories)
        _collapsible(
          context,
          title: category.isEmpty
              ? S.of(context).tag_category_other
              : beautifyName(category),
          selectedCount: byCategory[category]!.where(_draft.hasTag).length,
          children: [
            _chipWrap(
              (byCategory[category]!
                    ..sort((a, b) => _norm(a.name).compareTo(_norm(b.name))))
                  .map(
                    (tag) => FilterChip(
                      label: Text(tag.name),
                      selected: _draft.hasTag(tag),
                      onSelected: (_) => _draft.toggleTag(tag),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
    ];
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
              style: icon != null ? theme.textTheme.titleMedium : textStyle,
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
          Text(title, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
