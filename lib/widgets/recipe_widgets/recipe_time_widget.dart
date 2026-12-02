import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';
import '../../utilities/time_functions.dart';
import '../core_widgets/section_card.dart';

/// Total, preparation, waiting and cooking times, side by side.
class RecipeTimeWidget extends StatelessWidget {
  final int preparationTime;
  final int waitingTime;
  final int cookingTime;
  final VoidCallback? onEdit;

  const RecipeTimeWidget({
    super.key,
    required this.preparationTime,
    required this.waitingTime,
    required this.cookingTime,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final int totalTime = preparationTime + waitingTime + cookingTime;
    return SectionCard(
      title: s.time_widget_text,
      icon: FontAwesomeIcons.clock,
      onEdit: onEdit,
      child: Wrap(
        alignment: WrapAlignment.spaceAround,
        spacing: 24,
        runSpacing: 12,
        children: [
          _TimeStat(label: s.time_widget_total, minutes: totalTime, main: true),
          _TimeStat(label: s.time_widget_preparation, minutes: preparationTime),
          _TimeStat(label: s.time_widget_waiting, minutes: waitingTime),
          _TimeStat(label: s.time_widget_cooking, minutes: cookingTime),
        ],
      ),
    );
  }
}

class _TimeStat extends StatelessWidget {
  final String label;
  final int minutes;
  final bool main;

  const _TimeStat({required this.label, required this.minutes, this.main = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 2),
        Text(
          minutesToTime(minutes),
          style: (main ? theme.textTheme.displayMedium : theme.textTheme.bodyLarge)?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
