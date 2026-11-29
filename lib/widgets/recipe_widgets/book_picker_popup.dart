import 'package:flutter/material.dart';
import '../../generated/l10n.dart';
import '../../models/data_model.dart';

/// Picks a book: tap one to choose it (same pattern as the other "pick one" dialogs).
Future<String?> showBookPickerDialog({required BuildContext context, required List<Book> books}) async {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) => SimpleDialog(
      title: Text(S.of(context).recipe_page_book_picker_title),
      children: books
          .map((book) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, book.id),
                child: Text(book.name, style: Theme.of(context).textTheme.bodyLarge),
              ))
          .toList(),
    ),
  );
}
