import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../generated/l10n.dart';
import '../core_widgets/action_sheet.dart';

/// "Add a book": create a new one or join a shared one ("new" / "join").
Future<String?> showAddBookDialog({required BuildContext context}) {
  final s = S.of(context);
  return showActionSheet<String>(
    context,
    title: s.book_add_dialog_title,
    description: s.book_add_dialog_description,
    actions: [
      SheetAction('new', FontAwesomeIcons.plus, s.new_button),
      SheetAction('join', FontAwesomeIcons.link, s.join_button),
    ],
  );
}
