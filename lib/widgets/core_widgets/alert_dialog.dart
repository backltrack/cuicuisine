import 'package:flutter/material.dart';
import '../../generated/l10n.dart';
import 'neutral_style.dart';

/// Confirmation dialog: Cancel (neutral) + [action] (primary button).
/// [destructive] actions (delete, leave, discard...) are shown in the error color.
Future<bool?> showAlertDialog({
  required BuildContext context,
  required String title,
  required String action,
  bool destructive = false,
  Widget? description,
}) async {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(title),
      content: description,
      actions: <Widget>[
        TextButton(
          style: neutralTextButtonStyle(context),
          onPressed: () => Navigator.pop(context, false),
          child: Text(S.of(context).cancel),
        ),
        ElevatedButton(
          style: destructive ? destructiveButtonStyle(context) : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
}
