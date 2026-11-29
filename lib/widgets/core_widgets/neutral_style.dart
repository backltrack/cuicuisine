import 'package:flutter/material.dart';

/// Neutral styles: Material 3 widgets otherwise tint themselves with the accent
/// (orange) seed color. Tiles use the theme card color, texts the writing color.

Color neutralTextColor(BuildContext context) => Theme.of(context).textTheme.bodyLarge!.color!;

/// Card with the same background as the other tiles of the app (never accent tinted).
class NeutralCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;

  const NeutralCard({super.key, required this.child, this.margin});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).cardColor,
      surfaceTintColor: Colors.transparent,
      margin: margin,
      child: child,
    );
  }
}

/// Choice chip whose selection is shown with a neutral shade of the text color.
class NeutralChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const NeutralChoiceChip({super.key, required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final Color text = neutralTextColor(context);
    return ChoiceChip(
      label: Text(label),
      labelStyle: TextStyle(color: text, fontWeight: selected ? FontWeight.bold : FontWeight.normal),
      selected: selected,
      onSelected: onSelected,
      selectedColor: text.withValues(alpha: .18),
      checkmarkColor: text,
      side: BorderSide(color: text.withValues(alpha: selected ? .6 : .25)),
    );
  }
}

/// Multi-select chip (filters), same look as [NeutralChoiceChip].
class NeutralFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const NeutralFilterChip({super.key, required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final Color text = neutralTextColor(context);
    return FilterChip(
      label: Text(label),
      labelStyle: TextStyle(color: text, fontWeight: selected ? FontWeight.bold : FontWeight.normal),
      selected: selected,
      onSelected: onSelected,
      selectedColor: text.withValues(alpha: .18),
      checkmarkColor: text,
      side: BorderSide(color: text.withValues(alpha: selected ? .6 : .25)),
    );
  }
}

/// Secondary dialog action (Cancel...), as in alert_dialog.dart.
ButtonStyle neutralTextButtonStyle(BuildContext context) => TextButton.styleFrom(
  foregroundColor: Theme.of(context).colorScheme.onSurface,
  textStyle: const TextStyle(fontWeight: FontWeight.bold),
);

/// Primary button of a destructive action (delete, leave, discard...).
ButtonStyle destructiveButtonStyle(BuildContext context) => ElevatedButton.styleFrom(
  backgroundColor: Theme.of(context).colorScheme.error,
  foregroundColor: Theme.of(context).colorScheme.onError,
);

/// Theme for date pickers: selection in the text color instead of the accent.
Widget neutralPickerTheme(BuildContext context, Widget? child) {
  final theme = Theme.of(context);
  final Color text = neutralTextColor(context);
  return Theme(
    data: theme.copyWith(
      colorScheme: theme.colorScheme.copyWith(
        primary: text,
        onPrimary: theme.cardColor,
        secondaryContainer: text.withValues(alpha: .18),
        onSecondaryContainer: text,
        surfaceTint: Colors.transparent,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: theme.cardColor,
        headerBackgroundColor: theme.cardColor,
        headerForegroundColor: text,
        rangePickerBackgroundColor: theme.cardColor,
        rangePickerHeaderBackgroundColor: theme.cardColor,
        rangePickerHeaderForegroundColor: text,
        rangeSelectionBackgroundColor: text.withValues(alpha: .15),
        surfaceTintColor: Colors.transparent,
      ),
      textButtonTheme: TextButtonThemeData(style: neutralTextButtonStyle(context)),
    ),
    child: child!,
  );
}
