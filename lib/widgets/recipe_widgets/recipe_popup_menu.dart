import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../generated/l10n.dart';
import '../../models/data_model.dart';
import '../../themes/theme_mgr.dart';

List<PopupMenuItem> makeRecipePopupMenu(BuildContext context, AccessLevel userAccess, {bool isRecipe=false}) {
  return [
    // Add to shopping list
    /// v1
    // PopupMenuItem(
    //     child: Container(
    //       width: MediaQuery.of(context).size.width / 2,
    //       child: Row(
    //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //         children: [
    //           Text(S.of(context).recipe_menu_cart, style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge),
    //           Icon(Icons.add_shopping_cart_rounded)
    //         ],
    //       ),
    //     )
    // ),
    // Add to a shopping list
    PopupMenuItem(
        value: "add_to_shopping_list",
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(S.of(context).shopping_add_to_list, style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge)),
              FaIcon(FontAwesomeIcons.cartPlus, color: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color)
            ],
          ),
        )
    ),
    // Send to other book
    PopupMenuItem(
        value: "copy_into",
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.of(context).recipe_menu_copy_to_book, style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge),
              FaIcon(FontAwesomeIcons.copy, color: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color)
            ],
          ),
        )
    ),
    // share
    PopupMenuItem(
        value: "share",
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.of(context).recipe_menu_share, style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge),
              FaIcon(FontAwesomeIcons.share, color: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color)
            ],
          ),
        )
    ),
    // export to pdf
    if (isRecipe)
    PopupMenuItem(
        value: "export_to_pdf",
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.of(context).recipe_menu_export_to_pdf, style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge),
              FaIcon(FontAwesomeIcons.filePdf, color: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color)
            ],
          ),
        )
    ),
    // remove recipe
    if (userAccess.index > AccessLevel.read.index)
      PopupMenuItem(
        value: "remove",
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.of(context).recipe_menu_remove, style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge),
              FaIcon(FontAwesomeIcons.trashCan, color: ThemeMgr.getTheme(context)!.textTheme.bodyLarge!.color)
            ],
          ),
        ),
      ),
  ];
}
