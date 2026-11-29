import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Popup menu entry: label then icon, like the recipe menu (recipe_popup_menu.dart).
PopupMenuItem<T> iconMenuItem<T>(BuildContext context, {required T value, required String label, required IconData icon}) {
  final TextStyle textStyle = Theme.of(context).textTheme.bodyLarge!;
  return PopupMenuItem<T>(
    value: value,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 180),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: textStyle)),
          const SizedBox(width: 16),
          FaIcon(icon, size: 18, color: textStyle.color),
        ],
      ),
    ),
  );
}
