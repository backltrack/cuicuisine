import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../fonts/custom_icons.dart';
import '../../generated/l10n.dart';
import '../../models/recipe_filter.dart';
import '../../utilities/string_functions.dart';
import '../../utilities/time_functions.dart';

String sortLabel(BuildContext context, SortMethod method) {
  final s = S.of(context);
  switch (method) {
    case SortMethod.nameAsc:
      return s.sort_name_asc;
    case SortMethod.nameDesc:
      return s.sort_name_desc;
    case SortMethod.timeAsc:
      return s.sort_time_asc;
    case SortMethod.timeDesc:
      return s.sort_time_desc;
    case SortMethod.updatedDesc:
      return s.sort_updated_desc;
    case SortMethod.updatedAsc:
      return s.sort_updated_asc;
  }
}

IconData sortIcon(SortMethod method) {
  switch (method) {
    case SortMethod.nameAsc:
      return FontAwesomeIcons.arrowDownAZ;
    case SortMethod.nameDesc:
      return FontAwesomeIcons.arrowUpAZ;
    case SortMethod.timeAsc:
      return CustomIcons.sort_time_down;
    case SortMethod.timeDesc:
      return CustomIcons.sort_time_up;
    case SortMethod.updatedDesc:
      return CustomIcons.sort_last_down;
    case SortMethod.updatedAsc:
      return CustomIcons.sort_last_up;
  }
}

/// Sort / filter / favorites buttons displayed under the app bar,
/// followed by the active filter chips.
class RecipeToolbar extends StatelessWidget {
  final RecipeFilter filter;
  final SortMethod sortMethod;
  final ValueChanged<SortMethod> onSortChanged;
  final VoidCallback onOpenFilters;

  const RecipeToolbar({
    super.key,
    required this.filter,
    required this.sortMethod,
    required this.onSortChanged,
    required this.onOpenFilters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final Color fg = textStyle.color!;
    final int count = filter.activeCount;
    final ButtonStyle buttonStyle = TextButton.styleFrom(
      foregroundColor: fg,
      textStyle: textStyle,
    );

    return Material(
      // same look as the recipe tile popup menu
      color: theme.cardColor,
      elevation: 2,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // Sort
                      Flexible(
                        child: PopupMenuButton<SortMethod>(
                          tooltip: "",
                          initialValue: sortMethod,
                          onSelected: onSortChanged,
                          itemBuilder: (context) => SortMethod.values
                              .map(
                                (m) => PopupMenuItem<SortMethod>(
                                  value: m,
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 28,
                                        child: FaIcon(
                                          sortIcon(m),
                                          size: 16,
                                          color: fg,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          sortLabel(context, m),
                                          style: textStyle,
                                        ),
                                      ),
                                      if (m == sortMethod)
                                        FaIcon(FontAwesomeIcons.check, size: 18, color: fg),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FaIcon(
                                  sortIcon(sortMethod),
                                  size: 16,
                                  color: fg,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    sortLabel(context, sortMethod),
                                    style: textStyle,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(Icons.arrow_drop_down, color: fg),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Filters
                      TextButton.icon(
                        style: buttonStyle,
                        onPressed: onOpenFilters,
                        icon: Badge(
                          isLabelVisible: count > 0,
                          backgroundColor: theme.colorScheme.primary,
                          label: Text('$count'),
                          child: FaIcon(
                            FontAwesomeIcons.filter,
                            size: 16,
                            color: fg,
                          ),
                        ),
                        label: Text(S.of(context).filter_button),
                      ),
                    ],
                  ),
                ),
                // Favorites quick toggle (end of the toolbar)
                IconButton(
                  tooltip: S.of(context).filter_fav_only,
                  onPressed: () => filter.favoritesOnly = !filter.favoritesOnly,
                  icon: FaIcon(
                    filter.favoritesOnly
                        ? FontAwesomeIcons.solidStar
                        : FontAwesomeIcons.star,
                    size: 20,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
          if (!filter.isEmpty)
            SizedBox(
              height: 44,
              child: ActiveFilterChips(filter: filter, scrollable: true),
            ),
        ],
      ),
    );
  }
}

String filterItemLabel(FilterItem item) => item.isTag ? item.tag!.name : beautifyName(item.ingredient!);

/// "Plat ou Dessert", "sans noisette, arachide", "tomate".
String filterConditionLabel(S s, FilterCondition condition) {
  final labels = condition.items.map(filterItemLabel);
  return condition.exclude ? s.filter_without(labels.join(', ')) : labels.join(s.filter_or_separator);
}

IconData filterConditionIcon(FilterCondition condition) {
  if (condition.exclude) return FontAwesomeIcons.ban;
  if (condition.items.every((i) => i.isTag)) return FontAwesomeIcons.hashtag;
  if (condition.items.every((i) => !i.isTag)) return FontAwesomeIcons.carrot;
  return FontAwesomeIcons.filter;
}

/// Removable chips for every active filter (one per condition).
/// [scrollable]: single horizontal line (toolbar) instead of a wrap (filter page).
class ActiveFilterChips extends StatelessWidget {
  final RecipeFilter filter;
  final bool scrollable;

  const ActiveFilterChips({
    super.key,
    required this.filter,
    this.scrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    final List<Widget> chips = [
      if (filter.favoritesOnly)
        _chip(
          context,
          icon: FontAwesomeIcons.solidStar,
          label: S.of(context).filter_fav,
          onRemove: () => filter.favoritesOnly = false,
        ),
      if (filter.time > 0)
        _chip(
          context,
          icon: FontAwesomeIcons.clock,
          label:
              "${filter.isTimeMax ? "<" : ">"} ${minutesToTime(filter.time)}",
          onRemove: () => filter.time = 0,
        ),
      for (final condition in filter.conditions)
        if (condition.items.isNotEmpty)
          _chip(
            context,
            icon: filterConditionIcon(condition),
            label: filterConditionLabel(S.of(context), condition),
            onRemove: () => filter.removeCondition(condition),
          ),
    ];

    if (scrollable) {
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) => chips[i],
      );
    }
    return Wrap(spacing: 6, runSpacing: 6, children: chips);
  }

  Widget _chip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onRemove,
  }) {
    return InputChip(
      avatar: FaIcon(icon, size: 14),
      label: Text(label),
      onDeleted: onRemove,
      visualDensity: VisualDensity.compact,
    );
  }
}
