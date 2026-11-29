import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../widgets/core_widgets/my_text_field.dart';

/// Full page to type a name (same layout as the book and recipe name pages).
/// Pops with the trimmed name, or null when left empty / cancelled.
class NameEntryPage extends StatefulWidget {
  final String title;
  final String label;
  final String buttonLabel;
  final IconData icon;
  final String initialName;

  const NameEntryPage({
    super.key,
    required this.title,
    required this.label,
    required this.buttonLabel,
    this.icon = FontAwesomeIcons.fileLines,
    this.initialName = '',
  });

  @override
  State<NameEntryPage> createState() => _NameEntryPageState();
}

class _NameEntryPageState extends State<NameEntryPage> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    Navigator.pop(context, name.isEmpty ? null : name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: MyTextField(
          textEditingController: _controller,
          maxLength: 60,
          autofocus: true,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.sentences,
          icon: widget.icon,
          label: widget.label,
          onSubmit: _submit,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        label: Text(widget.buttonLabel),
        onPressed: _submit,
      ),
    );
  }
}

/// Pushes a [NameEntryPage] and returns the name.
Future<String?> askName(
  BuildContext context, {
  required String title,
  required String label,
  required String buttonLabel,
  IconData icon = FontAwesomeIcons.fileLines,
  String initialName = '',
}) {
  return Navigator.of(context).push<String>(MaterialPageRoute(
    builder: (_) => NameEntryPage(
      title: title,
      label: label,
      buttonLabel: buttonLabel,
      icon: icon,
      initialName: initialName,
    ),
  ));
}
