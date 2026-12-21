import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/data_model.dart';
import '../../models/seasonal_produce.dart';
import '../../themes/colors.dart';
import '../../utilities/open_recipe.dart';
import '../../utilities/seasonality.dart';
import '../../utilities/string_functions.dart';
import '../../utilities/time_functions.dart';
import '../../widgets/core_widgets/empty_state.dart';
import '../../widgets/core_widgets/neutral_style.dart';
import '../../widgets/recipe_widgets/recipe_avatar.dart';
import 'seasonal_calendar_page.dart';
import '../../widgets/core_widgets/profile_avatar.dart';

/// "Discover" tab: a random recipe from all the books, what is in season this
/// month, and the recipes of the user's books that use it.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final Random _random = Random();
  final int _month = DateTime.now().month;
  bool _seasonalOnly = false;
  String? _currentId;

  /// All recipes of all the user's books, with their book.
  List<(Recipe, Book)> _allRecipes() {
    final localMgr = DatabaseMgr().localMgr;
    return [
      for (final book in localMgr.getUserBooks())
        for (final recipe in localMgr.getRecipesFromBook(book.id)) (recipe, book),
    ];
  }

  void _pickAnother(List<(Recipe, Book)> pool) {
    if (pool.isEmpty) return;
    final candidates = pool.length > 1 ? pool.where((e) => e.$1.id != _currentId).toList() : pool;
    setState(() => _currentId = candidates[_random.nextInt(candidates.length)].$1.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final String locale = LocaleMgr.getLocale(context);
    final all = _allRecipes();
    final seasonal = all.where((e) => Seasonality.isInSeason(e.$1, _month)).toList()
      ..sort((a, b) => a.$1.name.toLowerCase().compareTo(b.$1.name.toLowerCase()));
    final pool = _seasonalOnly ? seasonal : all;

    // first pick, or the current one left the pool (filter changed, recipe deleted)
    if (pool.isNotEmpty && !pool.any((e) => e.$1.id == _currentId)) {
      _currentId = pool[_random.nextInt(pool.length)].$1.id;
    }
    final (Recipe, Book)? current = pool.where((e) => e.$1.id == _currentId).firstOrNull;

    return Scaffold(
      appBar: AppBar(leading: const ProfileAvatarButton(), title: Text(s.nav_discover)),
      body: RefreshIndicator(
        onRefresh: () async {
          await DatabaseMgr().synchronization.sync();
          if (mounted) setState(() {});
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
          children: [
            // ── Random pick ──
            _header(context, s.discover_random, FontAwesomeIcons.dice),
            if (all.isEmpty)
              EmptyState(message: s.discover_no_recipe, icon: FontAwesomeIcons.utensils)
            else ...[
              if (current != null) _randomCard(context, current) else EmptyState(message: s.discover_no_seasonal_recipe),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    NeutralChoiceChip(
                      label: s.discover_random_seasonal_only,
                      selected: _seasonalOnly,
                      onSelected: (v) => setState(() => _seasonalOnly = v),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: pool.length > 1 ? () => _pickAnother(pool) : null,
                      icon: const FaIcon(FontAwesomeIcons.dice, size: 16),
                      label: Text(s.discover_random_another),
                    ),
                  ],
                ),
              ),
            ],

            // ── In season this month ──
            _header(context, s.discover_in_season(monthName(_month, locale).toLowerCase()), FontAwesomeIcons.seedling),
            _seasonChips(context, locale),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: neutralTextButtonStyle(context),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SeasonalCalendarPage())),
                icon: const FaIcon(FontAwesomeIcons.calendarDays, size: 16),
                label: Text(s.calendar_open),
              ),
            ),

            // ── Seasonal recipes of the user's books ──
            _header(context, s.discover_seasonal_recipes, FontAwesomeIcons.utensils),
            if (seasonal.isEmpty)
              EmptyState(message: s.discover_no_seasonal_recipe)
            else
              ...seasonal.map((e) => _seasonalTile(context, e, locale)),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      child: Row(
        children: [
          FaIcon(icon, size: 18, color: theme.textTheme.bodyLarge!.color),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: theme.textTheme.displayMedium)),
        ],
      ),
    );
  }

  Widget _randomCard(BuildContext context, (Recipe, Book) entry) {
    final theme = Theme.of(context);
    final (recipe, book) = entry;
    final int time = recipe.getTotalTime();
    return NeutralCard(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openRecipeFromAnyBook(context, recipe.id).then((_) => mounted ? setState(() {}) : null),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              RecipeAvatar(recipe: recipe, radius: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name, style: theme.textTheme.displayMedium),
                    const SizedBox(height: 4),
                    Text(book.name, style: theme.textTheme.bodyMedium),
                    if (time > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          FaIcon(FontAwesomeIcons.clock, size: 13, color: theme.textTheme.bodyMedium!.color),
                          const SizedBox(width: 6),
                          Text(minutesToTime(time), style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Fruits and vegetables of the month, then those found all year round.
  Widget _seasonChips(BuildContext context, String locale) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final List<Produce> month = Seasonality.producesOfMonth(_month)
      ..sort((a, b) => a.name(locale).compareTo(b.name(locale)));
    final seasonal = month.where((p) => !p.allYear).toList();
    final allYear = month.where((p) => p.allYear).toList();

    Widget chips(List<Produce> produces, Color iconColor) => Wrap(
          spacing: 6,
          runSpacing: 6,
          children: produces
              .map((p) => Chip(
                    avatar: FaIcon(p.kind == ProduceKind.fruit ? FontAwesomeIcons.appleWhole : FontAwesomeIcons.carrot,
                        size: 12, color: iconColor),
                    label: Text(beautifyName(p.name(locale)), style: textStyle),
                    backgroundColor: theme.cardColor,
                    side: BorderSide(color: textStyle.color!.withValues(alpha: .25)),
                  ))
              .toList(),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          chips(seasonal, StatusColors.success),
          if (allYear.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
              child: Text(s.discover_all_year, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
            ),
            // available all year: not highlighted as "in season"
            chips(allYear, textStyle.color!.withValues(alpha: .6)),
          ],
        ],
      ),
    );
  }

  Widget _seasonalTile(BuildContext context, (Recipe, Book) entry, String locale) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final (recipe, book) = entry;
    final String produces = Seasonality.seasonalProducesOf(recipe).map((p) => p.name(locale)).join(', ');
    return ListTile(
      leading: RecipeAvatar(recipe: recipe, radius: 22),
      title: Text(recipe.name, style: theme.textTheme.bodyLarge),
      subtitle: Text('${s.discover_seasonal_with(produces)} · ${book.name}', maxLines: 2, overflow: TextOverflow.ellipsis),
      onTap: () => openRecipeFromAnyBook(context, recipe.id).then((_) => mounted ? setState(() {}) : null),
    );
  }
}
