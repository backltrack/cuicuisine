import 'package:flutter/material.dart';
import '../../generated/l10n.dart';
import 'neutral_style.dart';

Future<bool?> showInfoDialog({required context, required String title, Widget? description}) async {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(title),
      content: description,
      actions: <Widget>[
        TextButton(
          style: neutralTextButtonStyle(context),
          onPressed: () => Navigator.pop(context, false),
          child: Text(S.of(context).remind_me),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(S.of(context).understood),
        ),
      ],
    ),
  );
}
