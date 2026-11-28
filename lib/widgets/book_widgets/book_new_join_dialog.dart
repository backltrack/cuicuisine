import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../generated/l10n.dart';

/// "Add a book": create a new one or join a shared one ("new" / "join").
/// Bottom sheet, like the other "choose an action" menus (home "+" button).
Future<String?> showAddBookDialog({required BuildContext context}) async {
  final theme = Theme.of(context);
  final TextStyle textStyle = theme.textTheme.bodyLarge!;
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: theme.cardColor,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(S.of(context).book_add_dialog_title, style: theme.textTheme.displayMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(S.of(context).book_add_dialog_description, style: theme.textTheme.bodyMedium),
          ),
          ListTile(
            leading: FaIcon(FontAwesomeIcons.plus, size: 18, color: textStyle.color),
            title: Text(S.of(context).new_button, style: textStyle),
            onTap: () => Navigator.pop(context, "new"),
          ),
          ListTile(
            leading: FaIcon(FontAwesomeIcons.userPlus, size: 18, color: textStyle.color),
            title: Text(S.of(context).join_button, style: textStyle),
            onTap: () => Navigator.pop(context, "join"),
          ),
        ],
      ),
    ),
  );
}
