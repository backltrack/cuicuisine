import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../themes/theme_mgr.dart';

class MyTextField extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Function? onChanged;
  final Function? onSubmit;
  final bool bSubmitOnSuffixIconPressed;
  final Function? onTap;
  final TextEditingController? textEditingController;
  final bool autofocus;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  final String? suffixText;
  final IconData? suffixIcon;
  /// action of [suffixIcon] (else: submit when [bSubmitOnSuffixIconPressed])
  final VoidCallback? onSuffixIconPressed;
  final String? suffixIconTooltip;
  final bool isPassword;
  final int? maxLength;
  final int maxLines;
  final Color? overrideTextColor;
  final TextCapitalization? textCapitalization;

  const MyTextField({
    super.key,
    required this.label,
    this.icon,
    this.onChanged,
    this.onSubmit,
    this.onTap,
    this.textEditingController,
    this.autofocus=false,
    this.focusNode,
    this.keyboardType=TextInputType.name,
    this.textCapitalization,
    this.suffixText,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.suffixIconTooltip,
    this.isPassword=false,
    this.maxLength,
    this.maxLines=1,
    this.overrideTextColor,
    this.bSubmitOnSuffixIconPressed=false
  });

  @override
  _MyTextFieldState createState() => _MyTextFieldState();
}

class _MyTextFieldState extends State<MyTextField> {
  late FocusNode _focusNode;
  bool isFocused = false;

  bool isObscured = false;

  @override
  void initState() {
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
    }
    else {
      _focusNode = FocusNode();
    }

    _focusNode.addListener(() {
      setState(() {
        isFocused = _focusNode.hasFocus;
      });
    });

    isObscured = widget.isPassword;

    super.initState();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (widget.onSubmit != null &&
        event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter || event.logicalKey == LogicalKeyboardKey.numpadEnter) &&
        HardwareKeyboard.instance.isShiftPressed) {
      widget.onSubmit!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    var outlineInputBorder = OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(
            color: ThemeMgr.getTheme(context)!.textTheme.bodyMedium!.color!,
            width: 2
        )
    );

    return Container(
      padding: const EdgeInsets.all(8),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: widget.maxLines > 1 ? _handleKeyEvent : null,
        child: TextField(
          minLines: 1,
          maxLines: widget.maxLines,
          textInputAction: widget.maxLines > 1 ? TextInputAction.newline : null,
          inputFormatters: [
            if (widget.maxLength != null) LengthLimitingTextInputFormatter(widget.maxLength)
          ],
          keyboardType: widget.maxLines > 1 ? TextInputType.multiline : widget.keyboardType,
          textCapitalization: widget.textCapitalization ?? TextCapitalization.none,
          controller: widget.textEditingController,
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          obscureText: isObscured,
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: isFocused ? ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.copyWith(color: ThemeMgr.getTheme(context)!.primaryColor) : ThemeMgr.getTheme(context)!.textTheme.bodyLarge,
            prefixIcon: widget.icon != null ? (Icon(widget.icon, color: isFocused ? ThemeMgr.getTheme(context)!.primaryColor : ThemeMgr.getTheme(context)!.textTheme.bodyMedium!.color, size: 20)) : null,
            focusedBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(
                color: ThemeMgr.getTheme(context)!.primaryColor,
                width: 2
              )
            ),
            suffixText: widget.suffixText,
            suffixStyle: ThemeMgr.getTheme(context)!.textTheme.displayMedium,
            suffixIcon: widget.isPassword ? IconButton(
              padding: EdgeInsets.zero,
              icon: FaIcon(isObscured ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash, color: ThemeMgr.getTheme(context)!.textTheme.bodyMedium!.color, size: 20),
              onPressed: () {
                setState(() {
                  isObscured = !isObscured;
                });
              },
            ) : widget.suffixIcon != null ?
              IconButton(
                tooltip: widget.suffixIconTooltip,
                onPressed: widget.onSuffixIconPressed ?? (widget.bSubmitOnSuffixIconPressed ? () => widget.onSubmit!() : null),
                icon: Icon(widget.suffixIcon!, color: ThemeMgr.getTheme(context)!.textTheme.bodyMedium!.color, size: 20)
              )
              : null,
            border: outlineInputBorder,
            enabledBorder: outlineInputBorder,
          ),
          style: widget.overrideTextColor != null ? ThemeMgr.getTheme(context)!.textTheme.displayMedium!.copyWith(color: widget.overrideTextColor) : ThemeMgr.getTheme(context)!.textTheme.displayMedium,
          onChanged: (String val) {
            if (widget.onChanged != null) widget.onChanged!(val);
          },
          onTap: () {
            if (widget.onTap != null) {
              widget.onTap!();
            }
            else if (widget.keyboardType == TextInputType.number) {
              if (widget.textEditingController != null) {
                  widget.textEditingController!.selection = TextSelection(baseOffset: 0, extentOffset: widget.textEditingController!.text.length);
                }
              }
          },
          onSubmitted: (String val) {
            if (widget.onSubmit != null) widget.onSubmit!();
          }
        ),
      ),
    );
  }
}

/// Same look as [MyTextField] for other form fields (dropdowns...).
/// Wrap the field in `Padding(padding: EdgeInsets.all(8))` like MyTextField.
InputDecoration myInputDecoration(BuildContext context, {required String label, IconData? icon}) {
  final theme = ThemeMgr.getTheme(context)!;
  final border = OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: theme.textTheme.bodyMedium!.color!, width: 2),
  );
  return InputDecoration(
    labelText: label,
    labelStyle: theme.textTheme.bodyLarge,
    prefixIcon: icon != null ? Icon(icon, color: theme.textTheme.bodyMedium!.color, size: 20) : null,
    border: border,
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: theme.primaryColor, width: 2),
    ),
  );
}

