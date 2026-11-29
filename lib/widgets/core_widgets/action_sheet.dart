import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// One choice of an [showActionSheet].
class SheetAction<T> {
  final T value;
  final IconData icon;
  final String label;

  const SheetAction(this.value, this.icon, this.label);
}

/// "Choose an action" bottom sheet (add a book: new / join, a list: new / join...).
/// Returns the chosen value, null when dismissed.
Future<T?> showActionSheet<T>(
  BuildContext context, {
  String? title,
  String? description,
  required List<SheetAction<T>> actions,
}) {
  final theme = Theme.of(context);
  final TextStyle textStyle = theme.textTheme.bodyLarge!;
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: theme.cardColor,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(title, style: theme.textTheme.displayMedium),
            ),
          if (description != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(description, style: theme.textTheme.bodyMedium),
            ),
          if (title == null && description == null) const SizedBox(height: 8),
          for (final action in actions)
            ListTile(
              leading: FaIcon(action.icon, size: 18, color: textStyle.color),
              title: Text(action.label, style: textStyle),
              onTap: () => Navigator.pop(context, action.value),
            ),
        ],
      ),
    ),
  );
}
