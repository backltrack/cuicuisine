import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';
import '../../models/cellar_model.dart';
import '../../models/meal_plan_model.dart';
import '../../utilities/wine_pairing.dart';
import 'wine_tile.dart';

/// Picks a wine of the user's cellar for a dish of a menu: the suggestions for
/// its recipe first (with their compatibility), then the whole cellar.
Future<CellarWine?> showWinePicker(BuildContext context, PlannedDish dish) {
  return showModalBottomSheet<CellarWine>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .7,
      maxChildSize: .95,
      builder: (context, controller) => _WinePicker(dish: dish, controller: controller),
    ),
  );
}

class _WinePicker extends StatelessWidget {
  final PlannedDish dish;
  final ScrollController controller;

  const _WinePicker({required this.dish, required this.controller});

  static const List<String> _colorOrder = ['rouge', 'blanc', 'rose', 'effervescent', 'liquoreux', 'mute', 'orange'];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final suggestions = WinePairing.forDish(dish);
    final Set<String> suggested = {for (final w in suggestions) w.wine.id};
    int order(CellarWine w) {
      final int i = _colorOrder.indexOf(WinePairing.normalizeColor(w.color));
      return i < 0 ? _colorOrder.length : i;
    }
    final others = WinePairing.cellarWines.where((w) => w.stock > 0 && !suggested.contains(w.id)).toList()
      ..sort((a, b) {
        final int byColor = order(a).compareTo(order(b));
        return byColor != 0 ? byColor : (a.vintageYear ?? 9999).compareTo(b.vintageYear ?? 9999);
      });
    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
        );

    return ListView(
      controller: controller,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Row(
            children: [
              const FaIcon(FontAwesomeIcons.wineGlass, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(s.menu_wine_for(dish.recipeName), style: theme.textTheme.displayMedium)),
            ],
          ),
        ),
        if (suggestions.isNotEmpty) ...[
          header(s.cellar_suggestions),
          for (final w in suggestions)
            WineTile(wine: w.wine, compatibility: w.compatibility, onTap: () => Navigator.pop(context, w.wine)),
          const Divider(),
        ],
        header(s.menu_wine_whole_cellar),
        for (final w in others) WineTile(wine: w, onTap: () => Navigator.pop(context, w)),
      ],
    );
  }
}
