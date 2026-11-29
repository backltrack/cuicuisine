import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/seasonal_produce.dart';
import '../../themes/colors.dart';
import '../../utilities/string_functions.dart';
import '../../widgets/core_widgets/empty_state.dart';
import '../../widgets/core_widgets/my_text_field.dart';
import '../../widgets/core_widgets/neutral_style.dart';

String monthName(int month, String locale, {bool short = false}) {
  final String name = DateFormat(short ? 'MMM' : 'MMMM', locale).format(DateTime(2000, month));
  return name[0].toUpperCase() + name.substring(1);
}

/// Seasonal fruits and vegetables: by month, or searched with their 12-month season.
class SeasonalCalendarPage extends StatefulWidget {
  const SeasonalCalendarPage({super.key});

  @override
  State<SeasonalCalendarPage> createState() => _SeasonalCalendarPageState();
}

class _SeasonalCalendarPageState extends State<SeasonalCalendarPage> {
  int _month = DateTime.now().month;
  String _search = '';

  static String _norm(String s) => removeDiacritics(s.toLowerCase().trim());

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final String locale = LocaleMgr.getLocale(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.calendar_title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
        children: [
          MyTextField(
            label: s.calendar_search,
            icon: FontAwesomeIcons.magnifyingGlass,
            onChanged: (String v) => setState(() => _search = v),
          ),
          if (_search.trim().isEmpty) ..._monthView(context, locale) else ..._searchView(context, locale),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(s.calendar_source, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  // ── By month ───────────────────────────────────────────────────────

  List<Widget> _monthView(BuildContext context, String locale) {
    final s = S.of(context);
    final items = seasonalProduce.where((p) => p.inSeason(_month)).toList()
      ..sort((a, b) => _norm(a.name(locale)).compareTo(_norm(b.name(locale))));
    final vegetables = items.where((p) => p.kind == ProduceKind.vegetable).toList();
    final fruits = items.where((p) => p.kind == ProduceKind.fruit).toList();

    return [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            for (int m = 1; m <= 12; m++)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: NeutralChoiceChip(
                  label: monthName(m, locale),
                  selected: _month == m,
                  onSelected: (_) => setState(() => _month = m),
                ),
              ),
          ],
        ),
      ),
      _section(context, s.calendar_vegetables, FontAwesomeIcons.carrot, vegetables, locale),
      _section(context, s.calendar_fruits, FontAwesomeIcons.appleWhole, fruits, locale),
    ];
  }

  Widget _section(BuildContext context, String title, IconData icon, List<Produce> items, String locale) {
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(icon, size: 18, color: textStyle.color),
              const SizedBox(width: 10),
              Text('$title (${items.length})', style: theme.textTheme.displayMedium),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items
                .map((p) => Chip(
                      avatar: p.allYear ? null : const FaIcon(FontAwesomeIcons.solidCircle, size: 9, color: StatusColors.success),
                      label: Text(beautifyName(p.name(locale)), style: textStyle),
                      backgroundColor: theme.cardColor,
                      side: BorderSide(color: textStyle.color!.withValues(alpha: .25)),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // ── Search ─────────────────────────────────────────────────────────

  List<Widget> _searchView(BuildContext context, String locale) {
    final s = S.of(context);
    final String query = _norm(_search);
    final results = seasonalProduce
        .where((p) => _norm(p.fr).contains(query) || _norm(p.en).contains(query))
        .toList()
      ..sort((a, b) => _norm(a.name(locale)).compareTo(_norm(b.name(locale))));
    if (results.isEmpty) return [EmptyState(message: s.calendar_no_result, icon: FontAwesomeIcons.seedling)];
    return results.map((p) => _yearStrip(context, p, locale)).toList();
  }

  /// One produce and its 12 months, season in green, current month outlined.
  Widget _yearStrip(BuildContext context, Produce p, String locale) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final int now = DateTime.now().month;

    return NeutralCard(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FaIcon(p.kind == ProduceKind.fruit ? FontAwesomeIcons.appleWhole : FontAwesomeIcons.carrot,
                    size: 16, color: textStyle.color),
                const SizedBox(width: 8),
                Expanded(child: Text(beautifyName(p.name(locale)), style: textStyle.copyWith(fontWeight: FontWeight.bold))),
                if (p.allYear) Text(s.calendar_all_year, style: theme.textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int m = 1; m <= 12; m++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: p.inSeason(m)
                            ? StatusColors.success.withValues(alpha: .75)
                            : textStyle.color!.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(4),
                        border: m == now ? Border.all(color: textStyle.color!, width: 1.5) : null,
                      ),
                      child: Text(
                        monthName(m, locale, short: true).substring(0, 1),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: p.inSeason(m) ? Colors.white : textStyle.color,
                          fontWeight: m == now ? FontWeight.bold : FontWeight.normal,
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
}
