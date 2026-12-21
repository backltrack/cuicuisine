// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(version) => "New version available: ${version}";

  static String m1(version) =>
      "A new version of the app is available (${version}).";

  static String m2(version) => "Version ${version}";

  static String m3(name, book, count, recipe) =>
      "Give ${name} read access to the whole book “${book}”? ${name} will see its ${count} recipes, not only “${recipe}”.";

  static String m4(name) => "${name} can now read the book";

  static String m5(recipe) =>
      "Asks for access to the book (for the recipe “${recipe}”)";

  static String m6(range) => "Apogee ${range}";

  static String m7(count) =>
      "Replace your cellar with the ${count} wines in stock of this export?";

  static String m8(count) =>
      "${Intl.plural(count, one: '1 wine imported', other: '${count} wines imported')}";

  static String m9(date) => "Imported on ${date}";

  static String m10(count) =>
      "${Intl.plural(count, zero: 'No wine in stock', one: '1 wine in stock', other: '${count} wines in stock')}";

  static String m11(name) => "Remove ${name} from the list?";

  static String m12(book) => "Copy into “${book}”";

  static String m13(month) => "In season in ${month}";

  static String m14(produces) => "With: ${produces}";

  static String m15(count) =>
      "${Intl.plural(count, zero: 'No recipe', one: 'Show 1 recipe', other: 'Show ${count} recipes')}";

  static String m16(name) => "Create “${name}”";

  static String m17(name) => "New ingredient: ${name}";

  static String m18(count) =>
      "${Intl.plural(count, one: '1 ingredient to pick', other: '${count} ingredients to pick')}";

  static String m19(count) =>
      "${Intl.plural(count, zero: 'No step', one: '1 step', other: '${count} steps')}";

  static String m20(unit) => "Unit “${unit}” is not supported";

  static String m21(name) => "Link to “${name}”?";

  static String m22(list) =>
      "“${list}” already has items. Remove them before adding the menu ingredients?";

  static String m23(date) => "Week of ${date}";

  static String m24(name) => "Delete “${name}” and all its meals?";

  static String m25(count) =>
      "${Intl.plural(count, one: '1 guest', other: '${count} guests')}";

  static String m26(name) => "You joined “${name}”";

  static String m27(name) => "Leave “${name}”? You will lose access to it.";

  static String m28(count) =>
      "${Intl.plural(count, zero: 'No meal', one: '1 meal', other: '${count} meals')}";

  static String m29(count) =>
      "${Intl.plural(count, one: '1 recipe missing on this device was skipped', other: '${count} recipes missing on this device were skipped')}";

  static String m30(dish) => "Wine for “${dish}”";

  static String m31(email) =>
      "The data controller is the administrator of this Cuicuisine server. Contact: ${email}";

  static String m32(email) => "A verification code was sent to ${email}";

  static String m33(count) =>
      "${Intl.plural(count, zero: 'No ingredient', one: 'Add 1 ingredient', other: 'Add ${count} ingredients')}";

  static String m34(count, list) =>
      "${Intl.plural(count, one: '1 item added to ${list}', other: '${count} items added to ${list}')}";

  static String m35(name) =>
      "Delete the aisle “${name}”? Items already in your lists keep their aisle.";

  static String m36(name) => "Delete “${name}” and all its items?";

  static String m37(recipes) => "For: ${recipes}";

  static String m38(count) =>
      "${Intl.plural(count, zero: 'Nothing to buy', one: '1 item to buy', other: '${count} items to buy')}";

  static String m39(name) => "You joined “${name}”";

  static String m40(name) => "Leave “${name}”? You will lose access to it.";

  static String m41(quantity) => "Already in the list: ${quantity}";

  static String m42(total) => "Add up (${total})";

  static String m43(count) =>
      "${Intl.plural(count, one: '1 change refused: conflict', other: '${count} changes refused: conflict')}";

  static String m44(count) =>
      "${Intl.plural(count, one: '1 change refused: not authorized', other: '${count} changes refused: not authorized')}";

  static String m45(count) =>
      "${Intl.plural(count, one: '1 change refused: item not found', other: '${count} changes refused: items not found')}";

  static String m46(count) =>
      "${Intl.plural(count, one: '1 change sent', other: '${count} changes sent')}";

  static String m47(count) =>
      "${Intl.plural(count, one: '1 change not sent, will retry later', other: '${count} changes not sent, will retry later')}";

  static String m48(count, name) =>
      "This tag is used in ${count} recipe(s) (\"${name}\"). Deleting it will remove it from all these recipes.";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "account": MessageLookupByLibrary.simpleMessage("Account"),
        "account_edit_name": MessageLookupByLibrary.simpleMessage("Edit name"),
        "account_export":
            MessageLookupByLibrary.simpleMessage("Download my data"),
        "account_export_done":
            MessageLookupByLibrary.simpleMessage("Data exported"),
        "account_export_failed": MessageLookupByLibrary.simpleMessage(
            "The export failed, try again once connected."),
        "account_export_in_progress": MessageLookupByLibrary.simpleMessage(
            "Preparing the archive with all the pictures, it may take a minute…"),
        "account_name_label": MessageLookupByLibrary.simpleMessage("Name"),
        "add_book": MessageLookupByLibrary.simpleMessage("Add a book!"),
        "add_button": MessageLookupByLibrary.simpleMessage("Add"),
        "add_recipe_import":
            MessageLookupByLibrary.simpleMessage("Import from a website"),
        "add_recipe_new": MessageLookupByLibrary.simpleMessage("New recipe"),
        "app_up_to_date":
            MessageLookupByLibrary.simpleMessage("You have the latest version"),
        "app_update_available": m0,
        "app_update_banner": m1,
        "app_update_check":
            MessageLookupByLibrary.simpleMessage("Check for updates"),
        "app_update_check_failed": MessageLookupByLibrary.simpleMessage(
            "Could not reach the server to check for updates."),
        "app_update_checking":
            MessageLookupByLibrary.simpleMessage("Checking…"),
        "app_update_later": MessageLookupByLibrary.simpleMessage("Later"),
        "app_version": m2,
        "auth_code_label": MessageLookupByLibrary.simpleMessage("Code"),
        "auth_connexion": MessageLookupByLibrary.simpleMessage("Connexion"),
        "auth_download_apk":
            MessageLookupByLibrary.simpleMessage("Download the Android app"),
        "auth_email_label": MessageLookupByLibrary.simpleMessage("e-mail"),
        "auth_forgotten_password":
            MessageLookupByLibrary.simpleMessage("Forgotten password"),
        "auth_forgotten_password_method": MessageLookupByLibrary.simpleMessage(
            "Enter your email address to get the renewal code."),
        "auth_next": MessageLookupByLibrary.simpleMessage("Next"),
        "auth_password_label": MessageLookupByLibrary.simpleMessage("Password"),
        "auth_password_req_digit":
            MessageLookupByLibrary.simpleMessage("Digits"),
        "auth_password_req_len":
            MessageLookupByLibrary.simpleMessage("Length > "),
        "auth_password_req_sepcial":
            MessageLookupByLibrary.simpleMessage("Specials characters"),
        "auth_password_req_uplow":
            MessageLookupByLibrary.simpleMessage("Upper/Lower characters"),
        "auth_register": MessageLookupByLibrary.simpleMessage("Register"),
        "auth_register_lastname":
            MessageLookupByLibrary.simpleMessage("Last name"),
        "auth_register_name":
            MessageLookupByLibrary.simpleMessage("First name"),
        "auth_renewal_email_sent":
            MessageLookupByLibrary.simpleMessage("Email sent"),
        "auth_renewal_link":
            MessageLookupByLibrary.simpleMessage("Get renewal code by email"),
        "back_online": MessageLookupByLibrary.simpleMessage("Back online"),
        "book_access_accept":
            MessageLookupByLibrary.simpleMessage("Give access to the book"),
        "book_access_accept_confirm": m3,
        "book_access_accepted": m4,
        "book_access_decline": MessageLookupByLibrary.simpleMessage("Decline"),
        "book_access_declined":
            MessageLookupByLibrary.simpleMessage("Request declined"),
        "book_access_request_item": m5,
        "book_access_requests":
            MessageLookupByLibrary.simpleMessage("Access requests"),
        "book_add_dialog_description": MessageLookupByLibrary.simpleMessage(
            "Do you want to create a new book or join an existing one?"),
        "book_add_dialog_title":
            MessageLookupByLibrary.simpleMessage("New book"),
        "book_already_accessible":
            MessageLookupByLibrary.simpleMessage("Book already accessible"),
        "book_choice": MessageLookupByLibrary.simpleMessage("Pick a book!"),
        "book_creation_name": MessageLookupByLibrary.simpleMessage("Name"),
        "book_creation_title": MessageLookupByLibrary.simpleMessage("New book"),
        "book_ingredient_edition_title":
            MessageLookupByLibrary.simpleMessage("Edit master ingredient"),
        "book_ingredients_empty":
            MessageLookupByLibrary.simpleMessage("No ingredients yet"),
        "book_ingredients_merge":
            MessageLookupByLibrary.simpleMessage("Merge selected"),
        "book_ingredients_merge_keep":
            MessageLookupByLibrary.simpleMessage("Which ingredient to keep?"),
        "book_ingredients_merge_mode":
            MessageLookupByLibrary.simpleMessage("Merge mode"),
        "book_ingredients_title":
            MessageLookupByLibrary.simpleMessage("Master ingredients"),
        "book_join_scan": MessageLookupByLibrary.simpleMessage("Scan ID"),
        "book_join_title": MessageLookupByLibrary.simpleMessage("Join book"),
        "book_join_uid": MessageLookupByLibrary.simpleMessage("Book ID"),
        "book_rename_title":
            MessageLookupByLibrary.simpleMessage("Rename book"),
        "book_settings_ingredients":
            MessageLookupByLibrary.simpleMessage("Ingredients"),
        "book_settings_need_online": MessageLookupByLibrary.simpleMessage(
            "Internet connexion required to edit user rights."),
        "book_settings_page_title":
            MessageLookupByLibrary.simpleMessage("Book settings"),
        "book_settings_quit": MessageLookupByLibrary.simpleMessage("Quit"),
        "book_settings_remove": MessageLookupByLibrary.simpleMessage("Delete"),
        "book_settings_rename": MessageLookupByLibrary.simpleMessage("Rename"),
        "book_settings_share": MessageLookupByLibrary.simpleMessage("Share"),
        "book_settings_share_content1":
            MessageLookupByLibrary.simpleMessage("Add the book "),
        "book_settings_share_content2":
            MessageLookupByLibrary.simpleMessage(" to "),
        "book_settings_share_link":
            MessageLookupByLibrary.simpleMessage("Share with link"),
        "book_settings_share_qr":
            MessageLookupByLibrary.simpleMessage("Share with QR code"),
        "book_settings_tags": MessageLookupByLibrary.simpleMessage("Tags"),
        "book_settings_users": MessageLookupByLibrary.simpleMessage("Users"),
        "calendar_all_year": MessageLookupByLibrary.simpleMessage("All year"),
        "calendar_fruits": MessageLookupByLibrary.simpleMessage("Fruits"),
        "calendar_no_result": MessageLookupByLibrary.simpleMessage(
            "No fruit or vegetable found."),
        "calendar_open":
            MessageLookupByLibrary.simpleMessage("See the calendar"),
        "calendar_search":
            MessageLookupByLibrary.simpleMessage("Search a fruit or vegetable"),
        "calendar_source": MessageLookupByLibrary.simpleMessage(
            "Indicative seasons for metropolitan France."),
        "calendar_title":
            MessageLookupByLibrary.simpleMessage("Fruit & vegetable calendar"),
        "calendar_vegetables":
            MessageLookupByLibrary.simpleMessage("Vegetables"),
        "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
        "cellar_apogee": m6,
        "cellar_delete":
            MessageLookupByLibrary.simpleMessage("Delete my cellar"),
        "cellar_delete_confirm": MessageLookupByLibrary.simpleMessage(
            "Delete the copy of your cellar in Cuicuisine? Your PLOC cellar is not affected."),
        "cellar_description": MessageLookupByLibrary.simpleMessage(
            "Copy of your PLOC cellar, read only: PLOC stays the reference. Only wines in stock and their locations are imported."),
        "cellar_empty":
            MessageLookupByLibrary.simpleMessage("No cellar imported."),
        "cellar_how_to": MessageLookupByLibrary.simpleMessage(
            "Export your cellar from PLOC as CSV, then pick Vins.csv and, for the locations, Caves.csv."),
        "cellar_import":
            MessageLookupByLibrary.simpleMessage("Import from PLOC"),
        "cellar_import_confirm": m7,
        "cellar_import_done": m8,
        "cellar_import_failed": MessageLookupByLibrary.simpleMessage(
            "The import failed, try again once connected."),
        "cellar_import_no_wines_file": MessageLookupByLibrary.simpleMessage(
            "Pick the Vins.csv file exported by PLOC."),
        "cellar_import_replace":
            MessageLookupByLibrary.simpleMessage("Replace"),
        "cellar_imported_on": m9,
        "cellar_no_location":
            MessageLookupByLibrary.simpleMessage("No location"),
        "cellar_suggestions":
            MessageLookupByLibrary.simpleMessage("Wines from your cellar"),
        "cellar_title": MessageLookupByLibrary.simpleMessage("My wine cellar"),
        "cellar_used_for_pairing":
            MessageLookupByLibrary.simpleMessage("Cellars used for pairings"),
        "cellar_used_for_pairing_help": MessageLookupByLibrary.simpleMessage(
            "Only wines from the checked cellars are suggested with recipes and menus."),
        "cellar_wines_count": m10,
        "change_password":
            MessageLookupByLibrary.simpleMessage("Change password"),
        "change_password_issue": MessageLookupByLibrary.simpleMessage(
            "Something went wrong, try again."),
        "change_password_label_new":
            MessageLookupByLibrary.simpleMessage("New password"),
        "comment_remove_description": MessageLookupByLibrary.simpleMessage(
            "Do you really want to remove this comment?"),
        "comment_remove_title":
            MessageLookupByLibrary.simpleMessage("Remove comment"),
        "comment_widget_new":
            MessageLookupByLibrary.simpleMessage("New comment"),
        "comment_widget_title":
            MessageLookupByLibrary.simpleMessage("Comments"),
        "common_continue": MessageLookupByLibrary.simpleMessage("Continue"),
        "common_go_offline": MessageLookupByLibrary.simpleMessage("Go offline"),
        "common_members": MessageLookupByLibrary.simpleMessage("Members"),
        "common_owner": MessageLookupByLibrary.simpleMessage("owner"),
        "common_remove_member": m11,
        "common_reset": MessageLookupByLibrary.simpleMessage("Reset"),
        "common_save": MessageLookupByLibrary.simpleMessage("Save"),
        "common_share_link":
            MessageLookupByLibrary.simpleMessage("Share the link"),
        "common_shared_with_me":
            MessageLookupByLibrary.simpleMessage("Shared with me"),
        "common_you": MessageLookupByLibrary.simpleMessage("you"),
        "connexion_needed": MessageLookupByLibrary.simpleMessage(
            "You need to be online to log in."),
        "connexion_needed2": MessageLookupByLibrary.simpleMessage(
            "This action requires to be online"),
        "copy_intro": MessageLookupByLibrary.simpleMessage(
            "Each ingredient is mapped to an ingredient of the destination book: an existing one with the same name, else a new one. Tap a line to change it."),
        "copy_save": MessageLookupByLibrary.simpleMessage("Copy the recipe"),
        "copy_title": m12,
        "copy_unknown_ingredient":
            MessageLookupByLibrary.simpleMessage("Unknown ingredient"),
        "credits_developed_by":
            MessageLookupByLibrary.simpleMessage("Developed by"),
        "credits_license_label":
            MessageLookupByLibrary.simpleMessage("License"),
        "credits_plugins_title":
            MessageLookupByLibrary.simpleMessage("Open-source packages used"),
        "credits_title": MessageLookupByLibrary.simpleMessage("Credits"),
        "credits_wine_pairing_title":
            MessageLookupByLibrary.simpleMessage("Food and wine pairing"),
        "deeplink_recipe_not_found": MessageLookupByLibrary.simpleMessage(
            "Recipe not found. Make sure you have access to this book."),
        "disable": MessageLookupByLibrary.simpleMessage("Disable"),
        "discover_in_season": m13,
        "discover_no_recipe":
            MessageLookupByLibrary.simpleMessage("No recipe in your books."),
        "discover_no_seasonal_recipe": MessageLookupByLibrary.simpleMessage(
            "No seasonal recipe in your books this month."),
        "discover_random": MessageLookupByLibrary.simpleMessage("Random pick"),
        "discover_random_another":
            MessageLookupByLibrary.simpleMessage("Another one"),
        "discover_random_seasonal_only":
            MessageLookupByLibrary.simpleMessage("In season only"),
        "discover_seasonal_recipes":
            MessageLookupByLibrary.simpleMessage("Seasonal recipes"),
        "discover_seasonal_with": m14,
        "drawer_my_books": MessageLookupByLibrary.simpleMessage("My books"),
        "edit": MessageLookupByLibrary.simpleMessage("Edit"),
        "error_name_empty":
            MessageLookupByLibrary.simpleMessage("The name is empty"),
        "existing_user":
            MessageLookupByLibrary.simpleMessage("User already exists"),
        "filter_active": MessageLookupByLibrary.simpleMessage("Active filters"),
        "filter_button": MessageLookupByLibrary.simpleMessage("Filters"),
        "filter_fav": MessageLookupByLibrary.simpleMessage("Favorites"),
        "filter_fav_only":
            MessageLookupByLibrary.simpleMessage("Favorites only"),
        "filter_ingredients":
            MessageLookupByLibrary.simpleMessage("Ingredients"),
        "filter_none_active":
            MessageLookupByLibrary.simpleMessage("No active filter"),
        "filter_reset": MessageLookupByLibrary.simpleMessage("Reset"),
        "filter_show_results": m15,
        "filter_tags": MessageLookupByLibrary.simpleMessage("Tags"),
        "filter_time": MessageLookupByLibrary.simpleMessage("Time"),
        "filter_time_less": MessageLookupByLibrary.simpleMessage("Less than"),
        "filter_time_more": MessageLookupByLibrary.simpleMessage("More than"),
        "general_settings_awake":
            MessageLookupByLibrary.simpleMessage("Keep screen awake"),
        "general_settings_credits":
            MessageLookupByLibrary.simpleMessage("Credits"),
        "general_settings_export":
            MessageLookupByLibrary.simpleMessage("Owned books export"),
        "general_settings_import":
            MessageLookupByLibrary.simpleMessage("Books Import"),
        "general_settings_language":
            MessageLookupByLibrary.simpleMessage("Switch language"),
        "general_settings_server":
            MessageLookupByLibrary.simpleMessage("Server address"),
        "general_settings_signout":
            MessageLookupByLibrary.simpleMessage("Sign out"),
        "general_settings_synchronization":
            MessageLookupByLibrary.simpleMessage("Synchronization status"),
        "general_settings_theme":
            MessageLookupByLibrary.simpleMessage("Switch theme"),
        "images_edition_title":
            MessageLookupByLibrary.simpleMessage("Pictures"),
        "import_analyze": MessageLookupByLibrary.simpleMessage("Analyze"),
        "import_create": m16,
        "import_error_fetch_failed": MessageLookupByLibrary.simpleMessage(
            "The page could not be loaded."),
        "import_error_invalid_url":
            MessageLookupByLibrary.simpleMessage("This link is not valid."),
        "import_error_no_recipe": MessageLookupByLibrary.simpleMessage(
            "No recipe found on this page."),
        "import_error_offline":
            MessageLookupByLibrary.simpleMessage("Cannot reach the server."),
        "import_error_server": MessageLookupByLibrary.simpleMessage(
            "Server error, try again later."),
        "import_ignore":
            MessageLookupByLibrary.simpleMessage("Ignore this line"),
        "import_line_ignored": MessageLookupByLibrary.simpleMessage("Ignored"),
        "import_line_new": m17,
        "import_line_unresolved":
            MessageLookupByLibrary.simpleMessage("Pick an ingredient"),
        "import_paste": MessageLookupByLibrary.simpleMessage("Paste"),
        "import_remaining": m18,
        "import_save":
            MessageLookupByLibrary.simpleMessage("Import the recipe"),
        "import_steps_count": m19,
        "import_title": MessageLookupByLibrary.simpleMessage("Import a recipe"),
        "import_unsupported_unit": m20,
        "import_url_hint": MessageLookupByLibrary.simpleMessage(
            "Recipe link (Marmiton, 750g…)"),
        "info_share_book_description1": MessageLookupByLibrary.simpleMessage(
            "You\'re about to share this book."),
        "info_share_book_description2": MessageLookupByLibrary.simpleMessage(
            "By default, collaborators can only see recipes."),
        "info_share_book_description_collaborator":
            MessageLookupByLibrary.simpleMessage(
                "The book\'s owner can give them more rights or remove their access to the book at any moment."),
        "info_share_book_description_owner": MessageLookupByLibrary.simpleMessage(
            "You can give them more rights or remove their access to the book at any moment from the users parameters below."),
        "info_share_book_title":
            MessageLookupByLibrary.simpleMessage("Share a book"),
        "ingredient_advanced": MessageLookupByLibrary.simpleMessage("Advanced"),
        "ingredient_create_new_book_ingredient":
            MessageLookupByLibrary.simpleMessage("Create a new BookIngredient"),
        "ingredient_density": MessageLookupByLibrary.simpleMessage("Density"),
        "ingredient_density_updated":
            MessageLookupByLibrary.simpleMessage("Ingredient density updated"),
        "ingredient_edit_book_ingredient":
            MessageLookupByLibrary.simpleMessage("Edit master ingredient"),
        "ingredient_edition_title":
            MessageLookupByLibrary.simpleMessage("Ingredient"),
        "ingredient_link_suggestion": m21,
        "ingredient_linked_recipe":
            MessageLookupByLibrary.simpleMessage("Linked recipe"),
        "ingredient_linked_recipe_locked": MessageLookupByLibrary.simpleMessage(
            "Recipe from a book you cannot access"),
        "ingredient_linked_recipe_none": MessageLookupByLibrary.simpleMessage(
            "None: tap to link a recipe (e.g. your shortcrust pastry)"),
        "ingredient_locked_description": MessageLookupByLibrary.simpleMessage(
            "This ingredient points to a recipe from a book you cannot access. You can ask its owner for read access to this book: you will then see all its recipes, including this one."),
        "ingredient_name": MessageLookupByLibrary.simpleMessage("Name"),
        "ingredient_open_recipe":
            MessageLookupByLibrary.simpleMessage("Open the recipe"),
        "ingredient_pick_recipe":
            MessageLookupByLibrary.simpleMessage("Recipe to link"),
        "ingredient_proportion_coeff":
            MessageLookupByLibrary.simpleMessage("Multiplying factor"),
        "ingredient_quantity": MessageLookupByLibrary.simpleMessage("Quantity"),
        "ingredient_quantity_edition":
            MessageLookupByLibrary.simpleMessage("qty"),
        "ingredient_quantity_type_dialog_label":
            MessageLookupByLibrary.simpleMessage("Type"),
        "ingredient_quantity_type_dialog_name":
            MessageLookupByLibrary.simpleMessage("Quantity type"),
        "ingredient_recipe_suggestions":
            MessageLookupByLibrary.simpleMessage("Suggestions"),
        "ingredient_reset_overrides":
            MessageLookupByLibrary.simpleMessage("Reset to default"),
        "ingredient_select_or_create": MessageLookupByLibrary.simpleMessage(
            "Select an existing ingredient or create a new one"),
        "ingredient_unit": MessageLookupByLibrary.simpleMessage("Unity"),
        "ingredient_unlink_recipe":
            MessageLookupByLibrary.simpleMessage("Remove the link"),
        "ingredient_widget_quantity_type":
            MessageLookupByLibrary.simpleMessage("People"),
        "ingredient_widget_title":
            MessageLookupByLibrary.simpleMessage("Ingredients"),
        "join_button": MessageLookupByLibrary.simpleMessage("Join"),
        "loading": MessageLookupByLibrary.simpleMessage("Loading"),
        "loading_error": MessageLookupByLibrary.simpleMessage("Loading error"),
        "lost_password":
            MessageLookupByLibrary.simpleMessage("I lost my password"),
        "menu_access_already": MessageLookupByLibrary.simpleMessage(
            "You already have access to this book: sync to see the recipe."),
        "menu_access_requested": MessageLookupByLibrary.simpleMessage(
            "Book access request sent to its owner"),
        "menu_add_dish": MessageLookupByLibrary.simpleMessage("Add a dish"),
        "menu_add_meal": MessageLookupByLibrary.simpleMessage("Add a meal"),
        "menu_all_books": MessageLookupByLibrary.simpleMessage("All books"),
        "menu_clear": MessageLookupByLibrary.simpleMessage("Clear"),
        "menu_clear_list_first_description": m22,
        "menu_clear_list_first_title":
            MessageLookupByLibrary.simpleMessage("Clear the list first?"),
        "menu_course_custom": MessageLookupByLibrary.simpleMessage("Course"),
        "menu_course_dessert": MessageLookupByLibrary.simpleMessage("Dessert"),
        "menu_course_main": MessageLookupByLibrary.simpleMessage("Main course"),
        "menu_course_menu_only": MessageLookupByLibrary.simpleMessage(
            "You cannot edit this recipe\'s book: the course is kept in the menu only."),
        "menu_course_other": MessageLookupByLibrary.simpleMessage("Other"),
        "menu_course_saved_on_recipe": MessageLookupByLibrary.simpleMessage(
            "The course is also saved on the recipe."),
        "menu_course_starter": MessageLookupByLibrary.simpleMessage("Starter"),
        "menu_default_name": m23,
        "menu_delete": MessageLookupByLibrary.simpleMessage("Delete the menu"),
        "menu_delete_confirm": m24,
        "menu_delete_meal":
            MessageLookupByLibrary.simpleMessage("Delete the meal"),
        "menu_dish_quantity_help": MessageLookupByLibrary.simpleMessage(
            "This recipe is not counted in persons: choose the quantity to make for this meal."),
        "menu_edit": MessageLookupByLibrary.simpleMessage("Edit the menu"),
        "menu_edit_meal": MessageLookupByLibrary.simpleMessage("Edit the meal"),
        "menu_empty_day": MessageLookupByLibrary.simpleMessage("No meal"),
        "menu_export_pdf":
            MessageLookupByLibrary.simpleMessage("Export as PDF"),
        "menu_guests": m25,
        "menu_guests_label": MessageLookupByLibrary.simpleMessage("Guests"),
        "menu_join": MessageLookupByLibrary.simpleMessage("Join a menu"),
        "menu_join_confirm": MessageLookupByLibrary.simpleMessage(
            "Join this menu? You will be able to see and edit it."),
        "menu_join_failed": MessageLookupByLibrary.simpleMessage(
            "Could not join the menu. Check the link and your connection."),
        "menu_join_hint":
            MessageLookupByLibrary.simpleMessage("Menu link or code"),
        "menu_joined": m26,
        "menu_keep": MessageLookupByLibrary.simpleMessage("Keep"),
        "menu_leave": MessageLookupByLibrary.simpleMessage("Leave the menu"),
        "menu_leave_confirm": m27,
        "menu_locked_description": MessageLookupByLibrary.simpleMessage(
            "This dish comes from a book you cannot access. You can ask its owner for read access to this book: you will then see all its recipes, including this one."),
        "menu_locked_title":
            MessageLookupByLibrary.simpleMessage("Locked recipe"),
        "menu_meal_breakfast":
            MessageLookupByLibrary.simpleMessage("Breakfast"),
        "menu_meal_custom_label":
            MessageLookupByLibrary.simpleMessage("Meal name"),
        "menu_meal_dinner": MessageLookupByLibrary.simpleMessage("Dinner"),
        "menu_meal_lunch": MessageLookupByLibrary.simpleMessage("Lunch"),
        "menu_meal_other": MessageLookupByLibrary.simpleMessage("Other"),
        "menu_meal_snack": MessageLookupByLibrary.simpleMessage("Snack"),
        "menu_meals_count": m28,
        "menu_missing_recipes": m29,
        "menu_my_menus": MessageLookupByLibrary.simpleMessage("My menus"),
        "menu_name": MessageLookupByLibrary.simpleMessage("Menu name"),
        "menu_new": MessageLookupByLibrary.simpleMessage("New menu"),
        "menu_none": MessageLookupByLibrary.simpleMessage("No menu yet."),
        "menu_pdf_exported":
            MessageLookupByLibrary.simpleMessage("Menu exported"),
        "menu_period": MessageLookupByLibrary.simpleMessage("Period"),
        "menu_period_shrink_confirm": MessageLookupByLibrary.simpleMessage(
            "Meals outside the new period will be deleted."),
        "menu_pick_recipe":
            MessageLookupByLibrary.simpleMessage("Pick a recipe"),
        "menu_remove_dish":
            MessageLookupByLibrary.simpleMessage("Remove the dish"),
        "menu_request_access":
            MessageLookupByLibrary.simpleMessage("Request access to the book"),
        "menu_share": MessageLookupByLibrary.simpleMessage("Share the menu"),
        "menu_share_description": MessageLookupByLibrary.simpleMessage(
            "People who open this link join the menu and can edit it."),
        "menu_title": MessageLookupByLibrary.simpleMessage("Menus"),
        "menu_wine_change":
            MessageLookupByLibrary.simpleMessage("Change the wine"),
        "menu_wine_choose":
            MessageLookupByLibrary.simpleMessage("Choose a wine"),
        "menu_wine_for": m30,
        "menu_wine_remove":
            MessageLookupByLibrary.simpleMessage("Remove the wine"),
        "menu_wine_whole_cellar":
            MessageLookupByLibrary.simpleMessage("My whole cellar"),
        "nav_discover": MessageLookupByLibrary.simpleMessage("Discover"),
        "nav_menus": MessageLookupByLibrary.simpleMessage("Menus"),
        "nav_recipes": MessageLookupByLibrary.simpleMessage("Recipes"),
        "nav_shopping": MessageLookupByLibrary.simpleMessage("Shopping"),
        "new_button": MessageLookupByLibrary.simpleMessage("New"),
        "new_ingredient_title":
            MessageLookupByLibrary.simpleMessage("New ingredient"),
        "new_recipe_name": MessageLookupByLibrary.simpleMessage("New recipe"),
        "new_recipe_step": MessageLookupByLibrary.simpleMessage("New step"),
        "new_tag_category": MessageLookupByLibrary.simpleMessage("Category"),
        "new_tag_name": MessageLookupByLibrary.simpleMessage("Name"),
        "new_tag_title": MessageLookupByLibrary.simpleMessage("New tag"),
        "no_recipe":
            MessageLookupByLibrary.simpleMessage("No recipe available"),
        "no_tag": MessageLookupByLibrary.simpleMessage("notag"),
        "offline_alert_description": MessageLookupByLibrary.simpleMessage(
            "Do you want to go offline? Every modification will be synchronized when the connexion is back."),
        "offline_alert_title": MessageLookupByLibrary.simpleMessage("Offline"),
        "offline_refused_toast": MessageLookupByLibrary.simpleMessage(
            "Wait for the Internet return or try to connect to another server."),
        "ok": MessageLookupByLibrary.simpleMessage("OK"),
        "onboarding_books_desc": MessageLookupByLibrary.simpleMessage(
            "Organize your recipes into books. Create several for different occasions: everyday, holidays, travels..."),
        "onboarding_books_title": MessageLookupByLibrary.simpleMessage("Books"),
        "onboarding_next": MessageLookupByLibrary.simpleMessage("Next"),
        "onboarding_ready_desc": MessageLookupByLibrary.simpleMessage(
            "Choose your language and start cooking!"),
        "onboarding_ready_title":
            MessageLookupByLibrary.simpleMessage("Let\'s go!"),
        "onboarding_recipes_desc": MessageLookupByLibrary.simpleMessage(
            "Add your recipes with ingredients, preparation steps, photos and comments."),
        "onboarding_recipes_title":
            MessageLookupByLibrary.simpleMessage("Recipes"),
        "onboarding_sharing_desc": MessageLookupByLibrary.simpleMessage(
            "Share your books with your loved ones. Choose each collaborator\'s rights: read, write or admin."),
        "onboarding_sharing_title":
            MessageLookupByLibrary.simpleMessage("Sharing"),
        "onboarding_skip": MessageLookupByLibrary.simpleMessage("Skip"),
        "onboarding_start": MessageLookupByLibrary.simpleMessage("Get started"),
        "outdated_version_banner": MessageLookupByLibrary.simpleMessage(
            "Your app version is outdated. Update to continue using all features."),
        "outdated_version_download":
            MessageLookupByLibrary.simpleMessage("Download update"),
        "outdated_version_login_blocked": MessageLookupByLibrary.simpleMessage(
            "Please update the app to log in."),
        "page_not_found":
            MessageLookupByLibrary.simpleMessage("Page not found"),
        "popup_delete_description_as_collaborator":
            MessageLookupByLibrary.simpleMessage(
                "Are you sure you want to delete "),
        "popup_delete_description_as_owner":
            MessageLookupByLibrary.simpleMessage(
                "Do you really want to delete "),
        "popup_delete_description_user_warning":
            MessageLookupByLibrary.simpleMessage(" for all users?"),
        "popup_delete_for_all":
            MessageLookupByLibrary.simpleMessage(" for all users?"),
        "popup_delete_ownership_warning": MessageLookupByLibrary.simpleMessage(
            "You are not owner of this book."),
        "popup_delete_title": MessageLookupByLibrary.simpleMessage("Delete"),
        "popup_loose_data_1": MessageLookupByLibrary.simpleMessage(
            "You may loose data, please use the"),
        "popup_loose_data_2":
            MessageLookupByLibrary.simpleMessage("button to save your work.\n"),
        "popup_loose_data_3": MessageLookupByLibrary.simpleMessage(
            "Do you really want to go back without saving?"),
        "popup_loose_data_title":
            MessageLookupByLibrary.simpleMessage("Leave without saving"),
        "popup_quit_description": MessageLookupByLibrary.simpleMessage(
            "Do you really want to leave "),
        "popup_quit_title": MessageLookupByLibrary.simpleMessage("Leave"),
        "popup_remove_image_description": MessageLookupByLibrary.simpleMessage(
            "Do you really want to remove this picture?"),
        "popup_remove_user_description": MessageLookupByLibrary.simpleMessage(
            "Do you really want to remove the access to "),
        "popup_remove_user_title":
            MessageLookupByLibrary.simpleMessage("Remove"),
        "privacy_contact_unavailable": MessageLookupByLibrary.simpleMessage(
            "(address shown once connected to the server)"),
        "privacy_controller": m31,
        "privacy_controller_title":
            MessageLookupByLibrary.simpleMessage("Data controller"),
        "privacy_data": MessageLookupByLibrary.simpleMessage(
            "Account: name, email address, password (stored hashed, never in clear).\nContent: books, recipes, pictures, comments, tags and ingredients, favorites, shopping lists, menus, aisles and access requests.\nWine cellar (if you import it): read-only copy of the wines in stock of your PLOC cellar (name, vintage, color, appellation, apogee, location). No producers, purchases or tastings.\nTechnical: server logs (including IP address and date of requests)."),
        "privacy_data_title":
            MessageLookupByLibrary.simpleMessage("Data processed"),
        "privacy_intro": MessageLookupByLibrary.simpleMessage(
            "Cuicuisine is a recipe book app hosted on a personal server. This page explains which data is processed, why, and how to exercise your rights."),
        "privacy_purpose": MessageLookupByLibrary.simpleMessage(
            "This data is only used to run the service: syncing your recipes between your devices, sharing them with the people you invite, verifying your email and recovering your password. Legal basis: the service you ask for by creating an account (GDPR article 6.1.b). No advertising, no tracking, no resale."),
        "privacy_purpose_title":
            MessageLookupByLibrary.simpleMessage("Purposes and legal basis"),
        "privacy_read_policy":
            MessageLookupByLibrary.simpleMessage("Read the privacy policy"),
        "privacy_recipients": MessageLookupByLibrary.simpleMessage(
            "The people you share a book, a list or a menu with see that content. Emails (verification code, forgotten password) are sent through Gmail (Google), acting as a processor, which may process them in the United States under the EU–US Data Privacy Framework. The server and its backups are hosted in France."),
        "privacy_recipients_title":
            MessageLookupByLibrary.simpleMessage("Recipients"),
        "privacy_registration_notice": MessageLookupByLibrary.simpleMessage(
            "By creating an account, you agree that your data is processed as described in the privacy policy."),
        "privacy_retention": MessageLookupByLibrary.simpleMessage(
            "Account and content: until you delete your account.\nServer logs: 30 days.\nVerification and recovery codes: 15 minutes, erased one hour later at most.\nBackups: the last 15, older ones are erased.\nSession: signed out after 90 days without use, and on your other devices when you change your password."),
        "privacy_retention_title":
            MessageLookupByLibrary.simpleMessage("Retention"),
        "privacy_rights": MessageLookupByLibrary.simpleMessage(
            "At any time you can:\n• view and download your data (Account → Download my data);\n• correct your name (Account);\n• delete your account and your data (Account → Delete my account). Shared books, lists and menus you own are transferred to another member; the ones nobody else uses are deleted. Your comments are anonymized.\nFor any other request (email correction, objection, restriction, question), write to the contact above. You can also lodge a complaint with your data protection authority (in France: www.cnil.fr)."),
        "privacy_rights_title":
            MessageLookupByLibrary.simpleMessage("Your rights"),
        "privacy_security": MessageLookupByLibrary.simpleMessage(
            "Encrypted connection (HTTPS), email and password additionally encrypted when signing in, hashed passwords (bcrypt). On your device, data is erased when you sign out."),
        "privacy_security_title":
            MessageLookupByLibrary.simpleMessage("Security"),
        "privacy_title": MessageLookupByLibrary.simpleMessage("Privacy"),
        "privacy_updated": MessageLookupByLibrary.simpleMessage(
            "Last update: December 1, 2026"),
        "profile_offline": MessageLookupByLibrary.simpleMessage("Offline"),
        "profile_online": MessageLookupByLibrary.simpleMessage("Online"),
        "recipe_edition_ingredients_title":
            MessageLookupByLibrary.simpleMessage("Ingredients edition"),
        "recipe_edition_new_name":
            MessageLookupByLibrary.simpleMessage("Nouveau nom"),
        "recipe_edition_tags_title":
            MessageLookupByLibrary.simpleMessage("Tags edition"),
        "recipe_edition_time_title":
            MessageLookupByLibrary.simpleMessage("Time edition"),
        "recipe_edition_update": MessageLookupByLibrary.simpleMessage("Update"),
        "recipe_menu_cart": MessageLookupByLibrary.simpleMessage("Add to cart"),
        "recipe_menu_copy_to_book":
            MessageLookupByLibrary.simpleMessage("Copy into"),
        "recipe_menu_export_to_pdf":
            MessageLookupByLibrary.simpleMessage("Export to pdf"),
        "recipe_menu_remove": MessageLookupByLibrary.simpleMessage("Remove"),
        "recipe_menu_share": MessageLookupByLibrary.simpleMessage("Get link "),
        "recipe_no_wine_action":
            MessageLookupByLibrary.simpleMessage("No wine for this recipe"),
        "recipe_no_wine_done": MessageLookupByLibrary.simpleMessage(
            "No more wine suggested for this recipe. You can turn it back on in edit mode."),
        "recipe_page_book_picker_title":
            MessageLookupByLibrary.simpleMessage("Which books"),
        "recipe_wine_switch": MessageLookupByLibrary.simpleMessage(
            "Suggest wines with this recipe"),
        "recipe_wine_switch_help": MessageLookupByLibrary.simpleMessage(
            "Turn it off for recipes that need no wine (sauce, pastry, fruit salad…)."),
        "registration": MessageLookupByLibrary.simpleMessage("Registration"),
        "registration_code_button":
            MessageLookupByLibrary.simpleMessage("Confirm"),
        "registration_code_invalid":
            MessageLookupByLibrary.simpleMessage("Invalid or expired code."),
        "registration_code_label":
            MessageLookupByLibrary.simpleMessage("Code received by email"),
        "registration_code_sent": m32,
        "registration_code_title":
            MessageLookupByLibrary.simpleMessage("Check your email"),
        "registration_code_too_many": MessageLookupByLibrary.simpleMessage(
            "Too many codes requested: wait a minute before trying again."),
        "registration_email_exists": MessageLookupByLibrary.simpleMessage(
            "An account using this email address already exists."),
        "registration_failed": MessageLookupByLibrary.simpleMessage(
            "Registration failed, please try again later."),
        "registration_password_invalid": MessageLookupByLibrary.simpleMessage(
            "The password doesn\'t meet the security rules."),
        "remind_me": MessageLookupByLibrary.simpleMessage("Remind me"),
        "remove_account":
            MessageLookupByLibrary.simpleMessage("Remove my account"),
        "remove_account_agreement": MessageLookupByLibrary.simpleMessage(
            "By clicking the button below you agree to the permanent deletion of all your data, both local and cloud. The people you share your books with will no longer have access to them."),
        "remove_account_method": MessageLookupByLibrary.simpleMessage(
            "Confirm your email address in order to delete definitely your account."),
        "remove_button": MessageLookupByLibrary.simpleMessage("Remove"),
        "search": MessageLookupByLibrary.simpleMessage("Search"),
        "search_all_books": MessageLookupByLibrary.simpleMessage("All books"),
        "search_this_book": MessageLookupByLibrary.simpleMessage("This book"),
        "select_a_recipe":
            MessageLookupByLibrary.simpleMessage("Select a recipe"),
        "settings": MessageLookupByLibrary.simpleMessage("Settings"),
        "shopping_add_aisle": MessageLookupByLibrary.simpleMessage("New aisle"),
        "shopping_add_item_hint": MessageLookupByLibrary.simpleMessage(
            "Add an item (e.g. 2 kg apples)"),
        "shopping_add_to_list":
            MessageLookupByLibrary.simpleMessage("Add to shopping list"),
        "shopping_add_to_list_button": m33,
        "shopping_added": m34,
        "shopping_aisle": MessageLookupByLibrary.simpleMessage("Aisle"),
        "shopping_aisle_name":
            MessageLookupByLibrary.simpleMessage("Aisle name"),
        "shopping_aisles_title": MessageLookupByLibrary.simpleMessage("Aisles"),
        "shopping_clear":
            MessageLookupByLibrary.simpleMessage("Clear the list"),
        "shopping_clear_confirm": MessageLookupByLibrary.simpleMessage(
            "Remove all the items of the list?"),
        "shopping_csv_exported":
            MessageLookupByLibrary.simpleMessage("List exported"),
        "shopping_csv_header": MessageLookupByLibrary.simpleMessage(
            "Aisle;Item;Quantity;Unit;Checked;Recipes"),
        "shopping_delete_aisle_confirm": m35,
        "shopping_delete_list":
            MessageLookupByLibrary.simpleMessage("Delete the list"),
        "shopping_delete_list_confirm": m36,
        "shopping_edit_item": MessageLookupByLibrary.simpleMessage("Edit item"),
        "shopping_empty":
            MessageLookupByLibrary.simpleMessage("The list is empty."),
        "shopping_export_csv":
            MessageLookupByLibrary.simpleMessage("Export as CSV"),
        "shopping_from_recipes": m37,
        "shopping_group_by_aisle":
            MessageLookupByLibrary.simpleMessage("Group by aisle"),
        "shopping_in_cart": MessageLookupByLibrary.simpleMessage("In the cart"),
        "shopping_item_deleted":
            MessageLookupByLibrary.simpleMessage("Item deleted"),
        "shopping_item_name": MessageLookupByLibrary.simpleMessage("Item"),
        "shopping_items_count": m38,
        "shopping_join": MessageLookupByLibrary.simpleMessage("Join a list"),
        "shopping_join_confirm": MessageLookupByLibrary.simpleMessage(
            "Join this shopping list? You will be able to see and edit it."),
        "shopping_join_failed": MessageLookupByLibrary.simpleMessage(
            "Could not join the list. Check the link and your connection."),
        "shopping_join_hint":
            MessageLookupByLibrary.simpleMessage("List link or code"),
        "shopping_joined": m39,
        "shopping_leave":
            MessageLookupByLibrary.simpleMessage("Leave the list"),
        "shopping_leave_confirm": m40,
        "shopping_list": MessageLookupByLibrary.simpleMessage("Shopping cart"),
        "shopping_list_name": MessageLookupByLibrary.simpleMessage("List name"),
        "shopping_manage_aisles":
            MessageLookupByLibrary.simpleMessage("Manage aisles"),
        "shopping_my_lists": MessageLookupByLibrary.simpleMessage("My lists"),
        "shopping_new_list": MessageLookupByLibrary.simpleMessage("New list"),
        "shopping_no_list_offline": MessageLookupByLibrary.simpleMessage(
            "Connect to the server to create your shopping list."),
        "shopping_no_writable_list": MessageLookupByLibrary.simpleMessage(
            "No list available. Open the shopping lists once connected to create yours."),
        "shopping_personal_list":
            MessageLookupByLibrary.simpleMessage("My list"),
        "shopping_remove_checked":
            MessageLookupByLibrary.simpleMessage("Remove checked items"),
        "shopping_rename": MessageLookupByLibrary.simpleMessage("Rename"),
        "shopping_reset_aisles":
            MessageLookupByLibrary.simpleMessage("Back to default aisles"),
        "shopping_reset_aisles_confirm": MessageLookupByLibrary.simpleMessage(
            "Replace your aisles with the default ones? The aisles chosen for your ingredients are kept."),
        "shopping_servings": MessageLookupByLibrary.simpleMessage("For"),
        "shopping_share":
            MessageLookupByLibrary.simpleMessage("Share the list"),
        "shopping_share_description": MessageLookupByLibrary.simpleMessage(
            "People who open this link join the list and can edit it."),
        "shopping_sort_alpha":
            MessageLookupByLibrary.simpleMessage("Sort A to Z"),
        "shopping_title":
            MessageLookupByLibrary.simpleMessage("Shopping lists"),
        "shopping_undo": MessageLookupByLibrary.simpleMessage("Undo"),
        "shopping_unit_conflict_description": MessageLookupByLibrary.simpleMessage(
            "These ingredients are already in the list with another unit. Choose whether to convert and add them up, or keep a separate line."),
        "shopping_unit_conflict_existing": m41,
        "shopping_unit_conflict_merge": m42,
        "shopping_unit_conflict_separate":
            MessageLookupByLibrary.simpleMessage("Separate line"),
        "shopping_unit_conflict_title":
            MessageLookupByLibrary.simpleMessage("Different units"),
        "sign_out_popup_description": MessageLookupByLibrary.simpleMessage(
            "Do you really want to sign out?"),
        "sign_out_popup_title":
            MessageLookupByLibrary.simpleMessage("Sign out"),
        "sort_name_asc": MessageLookupByLibrary.simpleMessage("Name (A → Z)"),
        "sort_name_desc": MessageLookupByLibrary.simpleMessage("Name (Z → A)"),
        "sort_time_asc": MessageLookupByLibrary.simpleMessage("Quickest first"),
        "sort_time_desc": MessageLookupByLibrary.simpleMessage("Longest first"),
        "sort_updated_asc":
            MessageLookupByLibrary.simpleMessage("Least recently updated"),
        "sort_updated_desc":
            MessageLookupByLibrary.simpleMessage("Recently updated"),
        "step_edition_hint":
            MessageLookupByLibrary.simpleMessage("Write your step here..."),
        "step_edition_title":
            MessageLookupByLibrary.simpleMessage("RecipeStep"),
        "steps_edition_title": MessageLookupByLibrary.simpleMessage("Steps"),
        "steps_widget_step": MessageLookupByLibrary.simpleMessage("Step"),
        "steps_widget_title": MessageLookupByLibrary.simpleMessage("Steps"),
        "sync_failed_conflict": m43,
        "sync_failed_not_authorized": m44,
        "sync_failed_not_found": m45,
        "sync_pushed": m46,
        "sync_requeued": m47,
        "synchronization_queue":
            MessageLookupByLibrary.simpleMessage("Queue: "),
        "synchronization_status":
            MessageLookupByLibrary.simpleMessage("Status: "),
        "synchronization_status_failure":
            MessageLookupByLibrary.simpleMessage("Unknown status"),
        "synchronization_status_need_sync":
            MessageLookupByLibrary.simpleMessage("Need synchronization"),
        "synchronization_status_title":
            MessageLookupByLibrary.simpleMessage("Synchronization status"),
        "synchronization_status_up_to_date":
            MessageLookupByLibrary.simpleMessage("Up to date"),
        "synchronizing":
            MessageLookupByLibrary.simpleMessage("Synchronizing..."),
        "tag_category_other": MessageLookupByLibrary.simpleMessage("Other"),
        "tag_delete_used_confirm": MessageLookupByLibrary.simpleMessage(
            "Do you still want to delete it?"),
        "tag_delete_used_warning": m48,
        "time_minutes_abr": MessageLookupByLibrary.simpleMessage("min"),
        "time_widget_cooking": MessageLookupByLibrary.simpleMessage("Cooking"),
        "time_widget_preparation":
            MessageLookupByLibrary.simpleMessage("Preparation"),
        "time_widget_text": MessageLookupByLibrary.simpleMessage("Time"),
        "time_widget_total": MessageLookupByLibrary.simpleMessage("Total"),
        "time_widget_waiting": MessageLookupByLibrary.simpleMessage("Waiting"),
        "title": MessageLookupByLibrary.simpleMessage("Cookcorico"),
        "understood": MessageLookupByLibrary.simpleMessage("Understood"),
        "unit_cap": MessageLookupByLibrary.simpleMessage("cap"),
        "unit_cup": MessageLookupByLibrary.simpleMessage("cup"),
        "unit_drop": MessageLookupByLibrary.simpleMessage("drop"),
        "unit_pinch": MessageLookupByLibrary.simpleMessage("pinch"),
        "unit_tbs": MessageLookupByLibrary.simpleMessage("Tbs"),
        "unit_tsp": MessageLookupByLibrary.simpleMessage("tsp"),
        "weak_password":
            MessageLookupByLibrary.simpleMessage("Password too weak"),
        "wrong_password":
            MessageLookupByLibrary.simpleMessage("Wrong password"),
        "wrong_user":
            MessageLookupByLibrary.simpleMessage("User not recognized"),
        "you_are_offline":
            MessageLookupByLibrary.simpleMessage("You are offline")
      };
}
