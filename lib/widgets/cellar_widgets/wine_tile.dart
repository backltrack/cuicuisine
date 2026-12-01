import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';
import '../../models/cellar_model.dart';
import '../../themes/colors.dart';
import '../../utilities/wine_pairing.dart';

/// A wine of the cellar: bottle in the wine color, name and vintage,
/// appellation / region, apogee and location in the cellar.
class WineTile extends StatelessWidget {
  final CellarWine wine;
  final bool dense;

  /// Compatibility with the dish (%), shown when the wine is a suggestion.
  final int? compatibility;

  const WineTile({super.key, required this.wine, this.dense = false, this.compatibility});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final String origin = [wine.appellation, wine.region].firstWhere((v) => v.isNotEmpty, orElse: () => wine.country);
    final String apogee = wine.apogeeFrom == null
        ? ''
        : s.cellar_apogee(wine.apogeeTo == null ? '${wine.apogeeFrom}' : '${wine.apogeeFrom}–${wine.apogeeTo}');
    final details = [origin, apogee, ...wine.locations].where((v) => v.isNotEmpty).join(' · ');

    return ListTile(
      dense: dense,
      visualDensity: dense ? VisualDensity.compact : null,
      contentPadding: EdgeInsets.only(left: dense ? 8 : 16, right: 16),
      leading: FaIcon(FontAwesomeIcons.wineBottle, size: dense ? 18 : 22, color: WineColors.of(WinePairing.normalizeColor(wine.color))),
      title: Text(wine.label, style: theme.textTheme.bodyLarge),
      subtitle: details.isEmpty ? null : Text(details, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: compatibility != null
          ? _CompatibilityBadge(compatibility!)
          : (wine.stock > 1 ? Text('×${wine.stock}', style: theme.textTheme.bodyMedium) : null),
    );
  }
}

/// Compatibility percentage: a ring filled with the score, in the success
/// color when the pairing is very good.
class _CompatibilityBadge extends StatelessWidget {
  final int value;

  const _CompatibilityBadge(this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color text = theme.textTheme.bodyLarge!.color!;
    final Color color = value >= 80 ? StatusColors.success : text.withValues(alpha: .6);
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value / 100,
            strokeWidth: 3,
            color: color,
            backgroundColor: text.withValues(alpha: .12),
          ),
          Text('$value%', style: theme.textTheme.bodySmall!.copyWith(fontWeight: FontWeight.bold, color: text)),
        ],
      ),
    );
  }
}

/// "Wines from your cellar" for a dish: nothing at all when no wine matches.
class WineSuggestions extends StatelessWidget {
  final List<WineSuggestion> wines;
  final bool dense;

  const WineSuggestions({super.key, required this.wines, this.dense = false});

  @override
  Widget build(BuildContext context) {
    if (wines.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(dense ? 8 : 16, dense ? 4 : 16, 16, 4),
          child: Row(
            children: [
              FaIcon(FontAwesomeIcons.wineGlass, size: dense ? 14 : 18, color: theme.textTheme.bodyLarge!.color),
              const SizedBox(width: 10),
              Text(S.of(context).cellar_suggestions,
                  style: dense ? theme.textTheme.bodyMedium : theme.textTheme.displayMedium),
            ],
          ),
        ),
        ...wines.map((s) => WineTile(wine: s.wine, dense: dense, compatibility: s.compatibility)),
      ],
    );
  }
}
