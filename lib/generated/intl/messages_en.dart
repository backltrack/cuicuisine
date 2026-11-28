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

  static String m0(count) =>
      "${Intl.plural(count, zero: 'No recipe', one: 'Show 1 recipe', other: 'Show ${count} recipes')}";

  static String m1(name) => "Create “${name}”";

  static String m2(name) => "New ingredient: ${name}";

  static String m3(count) =>
      "${Intl.plural(count, one: '1 ingredient to pick', other: '${count} ingredients to pick')}";

  static String m4(count) =>
      "${Intl.plural(count, zero: 'No step', one: '1 step', other: '${count} steps')}";

  static String m5(unit) => "Unit “${unit}” is not supported";

  static String m6(count, name) =>
      "This tag is used in ${count} recipe(s) (\"${name}\"). Deleting it will remove it from all these recipes.";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "account": MessageLookupByLibrary.simpleMessage("Account"),
        "account_edit_name": MessageLookupByLibrary.simpleMessage("Edit name"),
        "account_name_label": MessageLookupByLibrary.simpleMessage("Name"),
        "add_book": MessageLookupByLibrary.simpleMessage("Add a book!"),
        "add_button": MessageLookupByLibrary.simpleMessage("Add"),
        "add_recipe_import":
            MessageLookupByLibrary.simpleMessage("Import from a website"),
        "add_recipe_new": MessageLookupByLibrary.simpleMessage("New recipe"),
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
        "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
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
        "connexion_needed": MessageLookupByLibrary.simpleMessage(
            "You need to be online to log in."),
        "connexion_needed2": MessageLookupByLibrary.simpleMessage(
            "This action requires to be online"),
        "credits_developed_by":
            MessageLookupByLibrary.simpleMessage("Developed by"),
        "credits_license_label":
            MessageLookupByLibrary.simpleMessage("License"),
        "credits_plugins_title":
            MessageLookupByLibrary.simpleMessage("Open-source packages used"),
        "credits_title": MessageLookupByLibrary.simpleMessage("Credits"),
        "deeplink_recipe_not_found": MessageLookupByLibrary.simpleMessage(
            "Recipe not found. Make sure you have access to this book."),
        "disable": MessageLookupByLibrary.simpleMessage("Disable"),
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
        "filter_show_results": m0,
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
        "import_create": m1,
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
        "import_line_new": m2,
        "import_line_unresolved":
            MessageLookupByLibrary.simpleMessage("Pick an ingredient"),
        "import_paste": MessageLookupByLibrary.simpleMessage("Paste"),
        "import_remaining": m3,
        "import_save":
            MessageLookupByLibrary.simpleMessage("Import the recipe"),
        "import_steps_count": m4,
        "import_title": MessageLookupByLibrary.simpleMessage("Import a recipe"),
        "import_unsupported_unit": m5,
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
        "ingredient_name": MessageLookupByLibrary.simpleMessage("Name"),
        "ingredient_proportion_coeff":
            MessageLookupByLibrary.simpleMessage("Multiplying factor"),
        "ingredient_quantity": MessageLookupByLibrary.simpleMessage("Quantity"),
        "ingredient_quantity_edition":
            MessageLookupByLibrary.simpleMessage("qty"),
        "ingredient_quantity_type_dialog_label":
            MessageLookupByLibrary.simpleMessage("Type"),
        "ingredient_quantity_type_dialog_name":
            MessageLookupByLibrary.simpleMessage("Quantity type"),
        "ingredient_reset_overrides":
            MessageLookupByLibrary.simpleMessage("Reset to default"),
        "ingredient_select_or_create": MessageLookupByLibrary.simpleMessage(
            "Select an existing ingredient or create a new one"),
        "ingredient_unit": MessageLookupByLibrary.simpleMessage("Unity"),
        "ingredient_widget_quantity_type":
            MessageLookupByLibrary.simpleMessage("People"),
        "ingredient_widget_title":
            MessageLookupByLibrary.simpleMessage("Ingredients"),
        "join_button": MessageLookupByLibrary.simpleMessage("Join"),
        "loading_error": MessageLookupByLibrary.simpleMessage("Loading error"),
        "lost_password":
            MessageLookupByLibrary.simpleMessage("I lost my password"),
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
        "recipe_page_book_picker_title":
            MessageLookupByLibrary.simpleMessage("Which books"),
        "registration": MessageLookupByLibrary.simpleMessage("Registration"),
        "remind_me": MessageLookupByLibrary.simpleMessage("Remind me"),
        "remove_account":
            MessageLookupByLibrary.simpleMessage("Remove my account"),
        "remove_account_agreement": MessageLookupByLibrary.simpleMessage(
            "By clicking the button below you agree to the permanent deletion of all your data, both local and cloud. The people you share your books with will no longer have access to them."),
        "remove_account_method": MessageLookupByLibrary.simpleMessage(
            "Confirm your email address in order to delete definitely your account."),
        "remove_button": MessageLookupByLibrary.simpleMessage("Remove"),
        "search": MessageLookupByLibrary.simpleMessage("Search"),
        "select_a_recipe":
            MessageLookupByLibrary.simpleMessage("Select a recipe"),
        "settings": MessageLookupByLibrary.simpleMessage("Settings"),
        "shopping_list": MessageLookupByLibrary.simpleMessage("Shopping cart"),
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
        "tag_delete_used_warning": m6,
        "time_minutes_abr": MessageLookupByLibrary.simpleMessage("min"),
        "time_widget_cooking": MessageLookupByLibrary.simpleMessage("Cooking"),
        "time_widget_preparation":
            MessageLookupByLibrary.simpleMessage("Preparation"),
        "time_widget_text": MessageLookupByLibrary.simpleMessage("Time"),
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
            MessageLookupByLibrary.simpleMessage("User not recognized")
      };
}
