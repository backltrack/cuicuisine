import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../generated/l10n.dart';
import '../utilities/breakpoints.dart';
import '../widgets/core_widgets/neutral_style.dart';
import 'discover/discover_page.dart';
import 'home_page.dart';
import 'meal_plans/meal_plans_page.dart';
import 'shopping/shopping_lists_page.dart';

/// Main navigation: Recipes (books, in the drawer), Discover, Menus, Shopping.
/// Bottom bar on phones, navigation rail on wide screens.
/// Tabs are built on their first visit (each one syncs when opened).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final Set<int> _visited = {0};
  // Discover is rebuilt at each visit: new random pick, fresh seasonal list
  int _discoverVisit = 0;

  void _select(int index) {
    setState(() {
      if (index == 1 && _index != 1) _discoverVisit++;
      _index = index;
      _visited.add(index);
    });
  }

  Widget _tab(int index) {
    if (!_visited.contains(index)) return const SizedBox.shrink();
    switch (index) {
      case 0:
        return const HomePage();
      case 1:
        return DiscoverPage(key: ValueKey(_discoverVisit));
      case 2:
        return const MealPlansPage();
      default:
        return const ShoppingListsPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final Color text = neutralTextColor(context);
    final destinations = [
      (FontAwesomeIcons.book, s.nav_recipes),
      (FontAwesomeIcons.compass, s.nav_discover),
      (FontAwesomeIcons.utensils, s.nav_menus),
      (FontAwesomeIcons.cartShopping, s.nav_shopping),
    ];
    final body = IndexedStack(index: _index, children: List.generate(4, _tab));
    // neutral selection (Material tints it with the orange accent otherwise)
    final Color indicator = text.withValues(alpha: .15);

    if (Breakpoints.isWide(context)) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              backgroundColor: theme.cardColor,
              indicatorColor: indicator,
              selectedIconTheme: IconThemeData(color: text),
              unselectedIconTheme: IconThemeData(color: text.withValues(alpha: .7)),
              selectedLabelTextStyle: theme.textTheme.bodyMedium!.copyWith(color: text, fontWeight: FontWeight.bold),
              unselectedLabelTextStyle: theme.textTheme.bodyMedium!.copyWith(color: text.withValues(alpha: .7)),
              destinations: destinations
                  .map((d) => NavigationRailDestination(icon: FaIcon(d.$1, size: 20), label: Text(d.$2)))
                  .toList(),
            ),
            VerticalDivider(width: 1, thickness: 1, color: theme.dividerColor),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: theme.cardColor,
          surfaceTintColor: Colors.transparent,
          indicatorColor: indicator,
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(color: states.contains(WidgetState.selected) ? text : text.withValues(alpha: .7), size: 20),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => theme.textTheme.bodyMedium!.copyWith(
              color: states.contains(WidgetState.selected) ? text : text.withValues(alpha: .7),
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          height: 64,
          destinations: destinations.map((d) => NavigationDestination(icon: FaIcon(d.$1), label: d.$2)).toList(),
        ),
      ),
    );
  }
}
