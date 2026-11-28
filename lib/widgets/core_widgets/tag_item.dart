import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../themes/theme_mgr.dart';

class TagItem extends StatelessWidget {
  final String title;
  final Function()? onRemove;

  const TagItem({super.key, required this.title, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Chip(
        label: Text(title, style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge),
        deleteIcon: FaIcon(FontAwesomeIcons.circleXmark),
        onDeleted: onRemove
    );
  }
}

