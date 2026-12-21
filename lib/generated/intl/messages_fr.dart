// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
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
  String get localeName => 'fr';

  static String m0(version) => "Nouvelle version disponible : ${version}";

  static String m1(version) =>
      "Une nouvelle version de l\'application est disponible (${version}).";

  static String m2(version) => "Version ${version}";

  static String m3(name, book, count, recipe) =>
      "Donner à ${name} l\'accès en lecture à tout le livre « ${book} » ? ${name} verra ses ${count} recettes, pas seulement « ${recipe} ».";

  static String m4(name) => "${name} a maintenant accès au livre en lecture";

  static String m5(recipe) =>
      "Demande l\'accès au livre (pour la recette « ${recipe} »)";

  static String m6(range) => "Apogée ${range}";

  static String m7(count) =>
      "Remplacer ta cave par les ${count} vins en stock de cet export ?";

  static String m8(count) =>
      "${Intl.plural(count, one: '1 vin importé', other: '${count} vins importés')}";

  static String m9(date) => "Importée le ${date}";

  static String m10(count) =>
      "${Intl.plural(count, zero: 'Aucun vin en stock', one: '1 vin en stock', other: '${count} vins en stock')}";

  static String m11(name) => "Retirer ${name} de la liste ?";

  static String m12(book) => "Copier dans « ${book} »";

  static String m13(month) => "De saison en ${month}";

  static String m14(produces) => "Avec : ${produces}";

  static String m15(count) =>
      "${Intl.plural(count, zero: 'Aucune recette', one: 'Voir 1 recette', other: 'Voir ${count} recettes')}";

  static String m16(name) => "Créer « ${name} »";

  static String m17(name) => "Nouvel ingrédient : ${name}";

  static String m18(count) =>
      "${Intl.plural(count, one: '1 ingrédient à choisir', other: '${count} ingrédients à choisir')}";

  static String m19(count) =>
      "${Intl.plural(count, zero: 'Aucune étape', one: '1 étape', other: '${count} étapes')}";

  static String m20(unit) => "Unité « ${unit} » non gérée";

  static String m21(name) => "Lier à « ${name} » ?";

  static String m22(list) =>
      "« ${list} » contient déjà des articles. Les retirer avant d\'ajouter les ingrédients du menu ?";

  static String m23(date) => "Semaine du ${date}";

  static String m24(name) => "Supprimer « ${name} » et tous ses repas ?";

  static String m25(count) =>
      "${Intl.plural(count, one: '1 convive', other: '${count} convives')}";

  static String m26(name) => "Tu as rejoint « ${name} »";

  static String m27(name) => "Quitter « ${name} » ? Tu n\'y auras plus accès.";

  static String m28(count) =>
      "${Intl.plural(count, zero: 'Aucun repas', one: '1 repas', other: '${count} repas')}";

  static String m29(count) =>
      "${Intl.plural(count, one: '1 recette absente de cet appareil a été ignorée', other: '${count} recettes absentes de cet appareil ont été ignorées')}";

  static String m30(dish) => "Vin pour « ${dish} »";

  static String m31(email) =>
      "Le responsable du traitement est l\'administrateur de ce serveur Cuicuisine. Contact : ${email}";

  static String m32(email) => "Un code de vérification a été envoyé à ${email}";

  static String m33(count) =>
      "${Intl.plural(count, zero: 'Aucun ingrédient', one: 'Ajouter 1 ingrédient', other: 'Ajouter ${count} ingrédients')}";

  static String m34(count, list) =>
      "${Intl.plural(count, one: '1 article ajouté à ${list}', other: '${count} articles ajoutés à ${list}')}";

  static String m35(name) =>
      "Supprimer le rayon « ${name} » ? Les articles déjà dans tes listes gardent leur rayon.";

  static String m36(name) => "Supprimer « ${name} » et tous ses articles ?";

  static String m37(recipes) => "Pour : ${recipes}";

  static String m38(count) =>
      "${Intl.plural(count, zero: 'Rien à acheter', one: '1 article à acheter', other: '${count} articles à acheter')}";

  static String m39(name) => "Tu as rejoint « ${name} »";

  static String m40(name) => "Quitter « ${name} » ? Tu n\'y auras plus accès.";

  static String m41(quantity) => "Déjà dans la liste : ${quantity}";

  static String m42(total) => "Additionner (${total})";

  static String m43(count) =>
      "${Intl.plural(count, one: '1 modification refusée : conflit', other: '${count} modifications refusées : conflit')}";

  static String m44(count) =>
      "${Intl.plural(count, one: '1 modification refusée : accès non autorisé', other: '${count} modifications refusées : accès non autorisé')}";

  static String m45(count) =>
      "${Intl.plural(count, one: '1 modification refusée : élément introuvable', other: '${count} modifications refusées : éléments introuvables')}";

  static String m46(count) =>
      "${Intl.plural(count, one: '1 modification envoyée', other: '${count} modifications envoyées')}";

  static String m47(count) =>
      "${Intl.plural(count, one: '1 modification non envoyée, nouvel essai plus tard', other: '${count} modifications non envoyées, nouvel essai plus tard')}";

  static String m48(count, name) =>
      "Ce tag est utilisé dans ${count} recette(s) (\"${name}\"). La suppression le retirera de toutes ces recettes.";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "account": MessageLookupByLibrary.simpleMessage("Compte"),
        "account_edit_name":
            MessageLookupByLibrary.simpleMessage("Modifier le nom"),
        "account_export":
            MessageLookupByLibrary.simpleMessage("Télécharger mes données"),
        "account_export_done":
            MessageLookupByLibrary.simpleMessage("Données exportées"),
        "account_export_failed": MessageLookupByLibrary.simpleMessage(
            "L\'export a échoué, réessaie une fois connecté."),
        "account_export_in_progress": MessageLookupByLibrary.simpleMessage(
            "Préparation de l\'archive avec toutes les photos, ça peut prendre une minute…"),
        "account_name_label": MessageLookupByLibrary.simpleMessage("Nom"),
        "add_book": MessageLookupByLibrary.simpleMessage("Ajoute un livre !"),
        "add_button": MessageLookupByLibrary.simpleMessage("Ajouter"),
        "add_recipe_import":
            MessageLookupByLibrary.simpleMessage("Importer depuis un site"),
        "add_recipe_new":
            MessageLookupByLibrary.simpleMessage("Nouvelle recette"),
        "app_up_to_date":
            MessageLookupByLibrary.simpleMessage("Tu as la dernière version"),
        "app_update_available": m0,
        "app_update_banner": m1,
        "app_update_check":
            MessageLookupByLibrary.simpleMessage("Vérifier les mises à jour"),
        "app_update_check_failed": MessageLookupByLibrary.simpleMessage(
            "Impossible de joindre le serveur pour vérifier les mises à jour."),
        "app_update_checking":
            MessageLookupByLibrary.simpleMessage("Vérification…"),
        "app_update_later": MessageLookupByLibrary.simpleMessage("Plus tard"),
        "app_version": m2,
        "auth_code_label": MessageLookupByLibrary.simpleMessage("Code"),
        "auth_connexion": MessageLookupByLibrary.simpleMessage("Connexion"),
        "auth_download_apk": MessageLookupByLibrary.simpleMessage(
            "Télécharger l\'application Android"),
        "auth_email_label": MessageLookupByLibrary.simpleMessage("e-mail"),
        "auth_forgotten_password":
            MessageLookupByLibrary.simpleMessage("Mot de passe oublié"),
        "auth_forgotten_password_method": MessageLookupByLibrary.simpleMessage(
            "Entre ton email pour obtenir le code de renouvellement du mot de passe"),
        "auth_next": MessageLookupByLibrary.simpleMessage("Suivant"),
        "auth_password_label":
            MessageLookupByLibrary.simpleMessage("Mot de passe"),
        "auth_password_req_digit":
            MessageLookupByLibrary.simpleMessage("Chiffres"),
        "auth_password_req_len":
            MessageLookupByLibrary.simpleMessage("Longueur > "),
        "auth_password_req_sepcial":
            MessageLookupByLibrary.simpleMessage("Caractères spéciaux"),
        "auth_password_req_uplow":
            MessageLookupByLibrary.simpleMessage("Caractères min/maj "),
        "auth_register":
            MessageLookupByLibrary.simpleMessage("Pas encore de compte ?"),
        "auth_register_lastname": MessageLookupByLibrary.simpleMessage("Nom"),
        "auth_register_name": MessageLookupByLibrary.simpleMessage("Prénom"),
        "auth_renewal_email_sent":
            MessageLookupByLibrary.simpleMessage("Email envoyé"),
        "auth_renewal_link":
            MessageLookupByLibrary.simpleMessage("Obtenir le code par email"),
        "back_online":
            MessageLookupByLibrary.simpleMessage("De nouveau en ligne"),
        "book_access_accept":
            MessageLookupByLibrary.simpleMessage("Donner l\'accès au livre"),
        "book_access_accept_confirm": m3,
        "book_access_accepted": m4,
        "book_access_decline": MessageLookupByLibrary.simpleMessage("Refuser"),
        "book_access_declined":
            MessageLookupByLibrary.simpleMessage("Demande refusée"),
        "book_access_request_item": m5,
        "book_access_requests":
            MessageLookupByLibrary.simpleMessage("Demandes d\'accès"),
        "book_add_dialog_description": MessageLookupByLibrary.simpleMessage(
            "Veux-tu créer un nouveau livre ou rejoindre un existant ?"),
        "book_add_dialog_title":
            MessageLookupByLibrary.simpleMessage("Nouveau livre"),
        "book_already_accessible":
            MessageLookupByLibrary.simpleMessage("Livre est déjà accessible"),
        "book_choice":
            MessageLookupByLibrary.simpleMessage("Choisis un livre !"),
        "book_creation_name": MessageLookupByLibrary.simpleMessage("Nom"),
        "book_creation_title":
            MessageLookupByLibrary.simpleMessage("Nouveau livre"),
        "book_ingredient_edition_title": MessageLookupByLibrary.simpleMessage(
            "Modifier l\'ingrédient maître"),
        "book_ingredients_empty":
            MessageLookupByLibrary.simpleMessage("Aucun ingrédient"),
        "book_ingredients_merge":
            MessageLookupByLibrary.simpleMessage("Fusionner la sélection"),
        "book_ingredients_merge_keep":
            MessageLookupByLibrary.simpleMessage("Quel ingrédient conserver ?"),
        "book_ingredients_merge_mode":
            MessageLookupByLibrary.simpleMessage("Mode fusion"),
        "book_ingredients_title":
            MessageLookupByLibrary.simpleMessage("Ingrédients maîtres"),
        "book_join_scan": MessageLookupByLibrary.simpleMessage("Scan ID"),
        "book_join_title":
            MessageLookupByLibrary.simpleMessage("Rejoindre un livre"),
        "book_join_uid": MessageLookupByLibrary.simpleMessage("ID du livre"),
        "book_rename_title":
            MessageLookupByLibrary.simpleMessage("Renommer le livre"),
        "book_settings_ingredients":
            MessageLookupByLibrary.simpleMessage("Ingrédients"),
        "book_settings_need_online": MessageLookupByLibrary.simpleMessage(
            "Une connexion internet est nécessaire pour éditer les droits utilisateur."),
        "book_settings_page_title":
            MessageLookupByLibrary.simpleMessage("Paramètres du livre"),
        "book_settings_quit": MessageLookupByLibrary.simpleMessage("Quitter"),
        "book_settings_remove":
            MessageLookupByLibrary.simpleMessage("Supprimer"),
        "book_settings_rename":
            MessageLookupByLibrary.simpleMessage("Renommer"),
        "book_settings_share": MessageLookupByLibrary.simpleMessage("Partager"),
        "book_settings_share_content1":
            MessageLookupByLibrary.simpleMessage("Ajoute le livre "),
        "book_settings_share_content2":
            MessageLookupByLibrary.simpleMessage(" à "),
        "book_settings_share_link":
            MessageLookupByLibrary.simpleMessage("Partager avec lien"),
        "book_settings_share_qr":
            MessageLookupByLibrary.simpleMessage("Partager avec code QR"),
        "book_settings_tags": MessageLookupByLibrary.simpleMessage("Tags"),
        "book_settings_users":
            MessageLookupByLibrary.simpleMessage("Utilisateurs"),
        "calendar_all_year":
            MessageLookupByLibrary.simpleMessage("Toute l\'année"),
        "calendar_fruits": MessageLookupByLibrary.simpleMessage("Fruits"),
        "calendar_no_result": MessageLookupByLibrary.simpleMessage(
            "Aucun fruit ni légume trouvé."),
        "calendar_open":
            MessageLookupByLibrary.simpleMessage("Voir le calendrier"),
        "calendar_search": MessageLookupByLibrary.simpleMessage(
            "Chercher un fruit ou un légume"),
        "calendar_source": MessageLookupByLibrary.simpleMessage(
            "Saisons indicatives pour la France métropolitaine."),
        "calendar_title": MessageLookupByLibrary.simpleMessage(
            "Calendrier des fruits et légumes"),
        "calendar_vegetables": MessageLookupByLibrary.simpleMessage("Légumes"),
        "cancel": MessageLookupByLibrary.simpleMessage("Annuler"),
        "cellar_apogee": m6,
        "cellar_delete":
            MessageLookupByLibrary.simpleMessage("Supprimer ma cave"),
        "cellar_delete_confirm": MessageLookupByLibrary.simpleMessage(
            "Supprimer la copie de ta cave dans Cuicuisine ? Ta cave PLOC n\'est pas touchée."),
        "cellar_description": MessageLookupByLibrary.simpleMessage(
            "Copie de ta cave PLOC, en lecture seule : PLOC reste la référence. Seuls les vins en stock et leurs emplacements sont importés."),
        "cellar_empty":
            MessageLookupByLibrary.simpleMessage("Aucune cave importée."),
        "cellar_how_to": MessageLookupByLibrary.simpleMessage(
            "Exporte ta cave depuis PLOC au format CSV, puis choisis Vins.csv et, pour les emplacements, Caves.csv."),
        "cellar_import":
            MessageLookupByLibrary.simpleMessage("Importer depuis PLOC"),
        "cellar_import_confirm": m7,
        "cellar_import_done": m8,
        "cellar_import_failed": MessageLookupByLibrary.simpleMessage(
            "L\'import a échoué, réessaie une fois connecté."),
        "cellar_import_no_wines_file": MessageLookupByLibrary.simpleMessage(
            "Choisis le fichier Vins.csv exporté par PLOC."),
        "cellar_import_replace":
            MessageLookupByLibrary.simpleMessage("Remplacer"),
        "cellar_imported_on": m9,
        "cellar_no_location":
            MessageLookupByLibrary.simpleMessage("Sans emplacement"),
        "cellar_suggestions":
            MessageLookupByLibrary.simpleMessage("Vins de ta cave"),
        "cellar_title": MessageLookupByLibrary.simpleMessage("Ma cave à vin"),
        "cellar_used_for_pairing": MessageLookupByLibrary.simpleMessage(
            "Caves utilisées pour les accords"),
        "cellar_used_for_pairing_help": MessageLookupByLibrary.simpleMessage(
            "Seuls les vins des caves cochées sont proposés avec les recettes et les menus."),
        "cellar_wines_count": m10,
        "change_password":
            MessageLookupByLibrary.simpleMessage("Changement mdp"),
        "change_password_issue": MessageLookupByLibrary.simpleMessage(
            "Un problème est survenu, essaie à nouveau."),
        "change_password_label_new":
            MessageLookupByLibrary.simpleMessage("Nouveau mot de passe"),
        "comment_remove_description": MessageLookupByLibrary.simpleMessage(
            "Veux-tu vraiment supprimer ce commentaire ?"),
        "comment_remove_title":
            MessageLookupByLibrary.simpleMessage("Supprimer un commentaire"),
        "comment_widget_new":
            MessageLookupByLibrary.simpleMessage("Nouveau commentaire"),
        "comment_widget_title":
            MessageLookupByLibrary.simpleMessage("Commentaires"),
        "common_continue": MessageLookupByLibrary.simpleMessage("Continuer"),
        "common_go_offline":
            MessageLookupByLibrary.simpleMessage("Passer hors ligne"),
        "common_members": MessageLookupByLibrary.simpleMessage("Membres"),
        "common_owner": MessageLookupByLibrary.simpleMessage("propriétaire"),
        "common_remove_member": m11,
        "common_reset": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
        "common_save": MessageLookupByLibrary.simpleMessage("Enregistrer"),
        "common_share_link":
            MessageLookupByLibrary.simpleMessage("Partager le lien"),
        "common_shared_with_me":
            MessageLookupByLibrary.simpleMessage("Partagées avec moi"),
        "common_you": MessageLookupByLibrary.simpleMessage("toi"),
        "connexion_needed": MessageLookupByLibrary.simpleMessage(
            "Attends d\'être en ligne pour pouvoir te connecter."),
        "connexion_needed2": MessageLookupByLibrary.simpleMessage(
            "Cette action nécessite une connexion."),
        "copy_intro": MessageLookupByLibrary.simpleMessage(
            "Chaque ingrédient est associé à un ingrédient du livre de destination : un ingrédient existant du même nom, sinon un nouvel ingrédient. Touche une ligne pour changer."),
        "copy_save": MessageLookupByLibrary.simpleMessage("Copier la recette"),
        "copy_title": m12,
        "copy_unknown_ingredient":
            MessageLookupByLibrary.simpleMessage("Ingrédient inconnu"),
        "credits_developed_by":
            MessageLookupByLibrary.simpleMessage("Développé par"),
        "credits_license_label":
            MessageLookupByLibrary.simpleMessage("Licence"),
        "credits_plugins_title": MessageLookupByLibrary.simpleMessage(
            "Bibliothèques open-source utilisées"),
        "credits_title": MessageLookupByLibrary.simpleMessage("Crédits"),
        "credits_wine_pairing_title":
            MessageLookupByLibrary.simpleMessage("Accords mets-vins"),
        "deeplink_recipe_not_found": MessageLookupByLibrary.simpleMessage(
            "Recette introuvable. Vérifie que tu as bien accès à ce livre."),
        "disable": MessageLookupByLibrary.simpleMessage("Désactiver"),
        "discover_in_season": m13,
        "discover_no_recipe": MessageLookupByLibrary.simpleMessage(
            "Aucune recette dans tes livres."),
        "discover_no_seasonal_recipe": MessageLookupByLibrary.simpleMessage(
            "Aucune recette de saison dans tes livres ce mois-ci."),
        "discover_random": MessageLookupByLibrary.simpleMessage("Au hasard"),
        "discover_random_another":
            MessageLookupByLibrary.simpleMessage("Une autre"),
        "discover_random_seasonal_only":
            MessageLookupByLibrary.simpleMessage("De saison uniquement"),
        "discover_seasonal_recipes":
            MessageLookupByLibrary.simpleMessage("Recettes de saison"),
        "discover_seasonal_with": m14,
        "drawer_my_books": MessageLookupByLibrary.simpleMessage("Mes livres"),
        "edit": MessageLookupByLibrary.simpleMessage("Modifier"),
        "error_name_empty":
            MessageLookupByLibrary.simpleMessage("Le nom est vide"),
        "existing_user":
            MessageLookupByLibrary.simpleMessage("Utilisateur déjà existant"),
        "filter_active": MessageLookupByLibrary.simpleMessage("Filtres actifs"),
        "filter_button": MessageLookupByLibrary.simpleMessage("Filtres"),
        "filter_fav": MessageLookupByLibrary.simpleMessage("Favoris"),
        "filter_fav_only":
            MessageLookupByLibrary.simpleMessage("Favoris uniquement"),
        "filter_ingredients":
            MessageLookupByLibrary.simpleMessage("Ingrédients"),
        "filter_none_active":
            MessageLookupByLibrary.simpleMessage("Aucun filtre actif"),
        "filter_reset": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
        "filter_show_results": m15,
        "filter_tags": MessageLookupByLibrary.simpleMessage("Tags"),
        "filter_time": MessageLookupByLibrary.simpleMessage("Temps"),
        "filter_time_less": MessageLookupByLibrary.simpleMessage("Moins de"),
        "filter_time_more": MessageLookupByLibrary.simpleMessage("Plus de"),
        "general_settings_awake":
            MessageLookupByLibrary.simpleMessage("Garder l\'écran allumé"),
        "general_settings_credits":
            MessageLookupByLibrary.simpleMessage("Crédits"),
        "general_settings_export":
            MessageLookupByLibrary.simpleMessage("Exporter mes livres"),
        "general_settings_import":
            MessageLookupByLibrary.simpleMessage("Importer des livres"),
        "general_settings_language":
            MessageLookupByLibrary.simpleMessage("Changer la langue"),
        "general_settings_server":
            MessageLookupByLibrary.simpleMessage("Adresse serveur"),
        "general_settings_signout":
            MessageLookupByLibrary.simpleMessage("Déconnexion"),
        "general_settings_synchronization":
            MessageLookupByLibrary.simpleMessage("État de la synchronisation"),
        "general_settings_theme":
            MessageLookupByLibrary.simpleMessage("Changer de thème"),
        "images_edition_title": MessageLookupByLibrary.simpleMessage("Photos"),
        "import_analyze": MessageLookupByLibrary.simpleMessage("Analyser"),
        "import_create": m16,
        "import_error_fetch_failed": MessageLookupByLibrary.simpleMessage(
            "Impossible de charger la page."),
        "import_error_invalid_url":
            MessageLookupByLibrary.simpleMessage("Ce lien n\'est pas valide."),
        "import_error_no_recipe": MessageLookupByLibrary.simpleMessage(
            "Aucune recette trouvée sur cette page."),
        "import_error_offline": MessageLookupByLibrary.simpleMessage(
            "Impossible de joindre le serveur."),
        "import_error_server": MessageLookupByLibrary.simpleMessage(
            "Erreur du serveur, réessaie plus tard."),
        "import_ignore":
            MessageLookupByLibrary.simpleMessage("Ignorer cette ligne"),
        "import_line_ignored": MessageLookupByLibrary.simpleMessage("Ignoré"),
        "import_line_new": m17,
        "import_line_unresolved":
            MessageLookupByLibrary.simpleMessage("Choisis un ingrédient"),
        "import_paste": MessageLookupByLibrary.simpleMessage("Coller"),
        "import_remaining": m18,
        "import_save":
            MessageLookupByLibrary.simpleMessage("Importer la recette"),
        "import_steps_count": m19,
        "import_title":
            MessageLookupByLibrary.simpleMessage("Importer une recette"),
        "import_unsupported_unit": m20,
        "import_url_hint": MessageLookupByLibrary.simpleMessage(
            "Lien de la recette (Marmiton, 750g…)"),
        "info_share_book_description1": MessageLookupByLibrary.simpleMessage(
            "Tu t\'apprêtes à partager ce livre."),
        "info_share_book_description2": MessageLookupByLibrary.simpleMessage(
            "Par défaut, les collaborateurs pourront seulement voir les recettes."),
        "info_share_book_description_collaborator":
            MessageLookupByLibrary.simpleMessage(
                "Le propriétaire du livre peut leur accorder plus de droits ou leurs retirer l\'accès à tout moment."),
        "info_share_book_description_owner": MessageLookupByLibrary.simpleMessage(
            "Tu peux leur accorder plus de droits ou leurs retirer l\'accès à tout moment depuis les paramètres utilisateurs ci-dessous."),
        "info_share_book_title":
            MessageLookupByLibrary.simpleMessage("Partager un livre"),
        "ingredient_advanced": MessageLookupByLibrary.simpleMessage("Avancé"),
        "ingredient_create_new_book_ingredient":
            MessageLookupByLibrary.simpleMessage(
                "Créer un nouveau BookIngredient"),
        "ingredient_density": MessageLookupByLibrary.simpleMessage("Densité"),
        "ingredient_density_updated": MessageLookupByLibrary.simpleMessage(
            "Densité de l\'ingrédient mise à jour"),
        "ingredient_edit_book_ingredient": MessageLookupByLibrary.simpleMessage(
            "Modifier l\'ingrédient maître"),
        "ingredient_edition_title":
            MessageLookupByLibrary.simpleMessage("Ingrédient"),
        "ingredient_link_suggestion": m21,
        "ingredient_linked_recipe":
            MessageLookupByLibrary.simpleMessage("Recette liée"),
        "ingredient_linked_recipe_locked": MessageLookupByLibrary.simpleMessage(
            "Recette d\'un livre auquel tu n\'as pas accès"),
        "ingredient_linked_recipe_none": MessageLookupByLibrary.simpleMessage(
            "Aucune : touche pour lier une recette (ex. ta pâte brisée)"),
        "ingredient_locked_description": MessageLookupByLibrary.simpleMessage(
            "Cet ingrédient renvoie à une recette d\'un livre auquel tu n\'as pas accès. Tu peux demander à son propriétaire l\'accès en lecture à ce livre : tu verras alors toutes ses recettes, dont celle-ci."),
        "ingredient_name": MessageLookupByLibrary.simpleMessage("Nom"),
        "ingredient_open_recipe":
            MessageLookupByLibrary.simpleMessage("Voir la recette"),
        "ingredient_pick_recipe":
            MessageLookupByLibrary.simpleMessage("Recette à lier"),
        "ingredient_proportion_coeff":
            MessageLookupByLibrary.simpleMessage("Coefficient multiplicateur"),
        "ingredient_quantity": MessageLookupByLibrary.simpleMessage("Quantité"),
        "ingredient_quantity_edition":
            MessageLookupByLibrary.simpleMessage("qté"),
        "ingredient_quantity_type_dialog_label":
            MessageLookupByLibrary.simpleMessage("Type"),
        "ingredient_quantity_type_dialog_name":
            MessageLookupByLibrary.simpleMessage("Type de quantité"),
        "ingredient_recipe_suggestions":
            MessageLookupByLibrary.simpleMessage("Suggestions"),
        "ingredient_reset_overrides":
            MessageLookupByLibrary.simpleMessage("Réinitialiser"),
        "ingredient_select_or_create": MessageLookupByLibrary.simpleMessage(
            "Sélectionne un ingrédient existant ou crée-en un nouveau"),
        "ingredient_unit": MessageLookupByLibrary.simpleMessage("Unité"),
        "ingredient_unlink_recipe":
            MessageLookupByLibrary.simpleMessage("Retirer le lien"),
        "ingredient_widget_quantity_type":
            MessageLookupByLibrary.simpleMessage("Personnes"),
        "ingredient_widget_title":
            MessageLookupByLibrary.simpleMessage("Ingrédients"),
        "join_button": MessageLookupByLibrary.simpleMessage("Rejoindre"),
        "loading": MessageLookupByLibrary.simpleMessage("Chargement"),
        "loading_error":
            MessageLookupByLibrary.simpleMessage("Erreur de chargement"),
        "lost_password": MessageLookupByLibrary.simpleMessage(
            "J\'ai perdu mon mot de passe"),
        "menu_access_already": MessageLookupByLibrary.simpleMessage(
            "Tu as déjà accès à ce livre : synchronise pour voir la recette."),
        "menu_access_requested": MessageLookupByLibrary.simpleMessage(
            "Demande d\'accès au livre envoyée à son propriétaire"),
        "menu_add_dish":
            MessageLookupByLibrary.simpleMessage("Ajouter un plat"),
        "menu_add_meal":
            MessageLookupByLibrary.simpleMessage("Ajouter un repas"),
        "menu_all_books":
            MessageLookupByLibrary.simpleMessage("Tous les livres"),
        "menu_clear": MessageLookupByLibrary.simpleMessage("Vider"),
        "menu_clear_list_first_description": m22,
        "menu_clear_list_first_title":
            MessageLookupByLibrary.simpleMessage("Vider la liste avant ?"),
        "menu_course_custom":
            MessageLookupByLibrary.simpleMessage("Type de plat"),
        "menu_course_dessert": MessageLookupByLibrary.simpleMessage("Dessert"),
        "menu_course_main": MessageLookupByLibrary.simpleMessage("Plat"),
        "menu_course_menu_only": MessageLookupByLibrary.simpleMessage(
            "Tu ne peux pas modifier le livre de cette recette : le type de plat reste dans le menu."),
        "menu_course_other": MessageLookupByLibrary.simpleMessage("Autre"),
        "menu_course_saved_on_recipe": MessageLookupByLibrary.simpleMessage(
            "Le type de plat est aussi enregistré sur la recette."),
        "menu_course_starter": MessageLookupByLibrary.simpleMessage("Entrée"),
        "menu_default_name": m23,
        "menu_delete":
            MessageLookupByLibrary.simpleMessage("Supprimer le menu"),
        "menu_delete_confirm": m24,
        "menu_delete_meal":
            MessageLookupByLibrary.simpleMessage("Supprimer le repas"),
        "menu_dish_quantity_help": MessageLookupByLibrary.simpleMessage(
            "Cette recette ne se compte pas en personnes : choisis la quantité à préparer pour ce repas."),
        "menu_edit": MessageLookupByLibrary.simpleMessage("Modifier le menu"),
        "menu_edit_meal":
            MessageLookupByLibrary.simpleMessage("Modifier le repas"),
        "menu_empty_day": MessageLookupByLibrary.simpleMessage("Aucun repas"),
        "menu_export_pdf":
            MessageLookupByLibrary.simpleMessage("Exporter en PDF"),
        "menu_guests": m25,
        "menu_guests_label": MessageLookupByLibrary.simpleMessage("Convives"),
        "menu_join": MessageLookupByLibrary.simpleMessage("Rejoindre un menu"),
        "menu_join_confirm": MessageLookupByLibrary.simpleMessage(
            "Rejoindre ce menu ? Tu pourras le consulter et le modifier."),
        "menu_join_failed": MessageLookupByLibrary.simpleMessage(
            "Impossible de rejoindre le menu. Vérifie le lien et ta connexion."),
        "menu_join_hint":
            MessageLookupByLibrary.simpleMessage("Lien ou code du menu"),
        "menu_joined": m26,
        "menu_keep": MessageLookupByLibrary.simpleMessage("Garder"),
        "menu_leave": MessageLookupByLibrary.simpleMessage("Quitter le menu"),
        "menu_leave_confirm": m27,
        "menu_locked_description": MessageLookupByLibrary.simpleMessage(
            "Ce plat vient d\'un livre auquel tu n\'as pas accès. Tu peux demander à son propriétaire l\'accès en lecture à ce livre : tu verras alors toutes ses recettes, dont celle-ci."),
        "menu_locked_title":
            MessageLookupByLibrary.simpleMessage("Recette verrouillée"),
        "menu_meal_breakfast":
            MessageLookupByLibrary.simpleMessage("Petit-déjeuner"),
        "menu_meal_custom_label":
            MessageLookupByLibrary.simpleMessage("Nom du repas"),
        "menu_meal_dinner": MessageLookupByLibrary.simpleMessage("Dîner"),
        "menu_meal_lunch": MessageLookupByLibrary.simpleMessage("Déjeuner"),
        "menu_meal_other": MessageLookupByLibrary.simpleMessage("Autre"),
        "menu_meal_snack": MessageLookupByLibrary.simpleMessage("Goûter"),
        "menu_meals_count": m28,
        "menu_missing_recipes": m29,
        "menu_my_menus": MessageLookupByLibrary.simpleMessage("Mes menus"),
        "menu_name": MessageLookupByLibrary.simpleMessage("Nom du menu"),
        "menu_new": MessageLookupByLibrary.simpleMessage("Nouveau menu"),
        "menu_none":
            MessageLookupByLibrary.simpleMessage("Aucun menu pour l\'instant."),
        "menu_pdf_exported":
            MessageLookupByLibrary.simpleMessage("Menu exporté"),
        "menu_period": MessageLookupByLibrary.simpleMessage("Période"),
        "menu_period_shrink_confirm": MessageLookupByLibrary.simpleMessage(
            "Les repas en dehors de la nouvelle période seront supprimés."),
        "menu_pick_recipe":
            MessageLookupByLibrary.simpleMessage("Choisir une recette"),
        "menu_remove_dish":
            MessageLookupByLibrary.simpleMessage("Retirer le plat"),
        "menu_request_access":
            MessageLookupByLibrary.simpleMessage("Demander l\'accès au livre"),
        "menu_share": MessageLookupByLibrary.simpleMessage("Partager le menu"),
        "menu_share_description": MessageLookupByLibrary.simpleMessage(
            "Les personnes qui ouvrent ce lien rejoignent le menu et peuvent le modifier."),
        "menu_title": MessageLookupByLibrary.simpleMessage("Menus"),
        "menu_wine_change":
            MessageLookupByLibrary.simpleMessage("Changer le vin"),
        "menu_wine_choose":
            MessageLookupByLibrary.simpleMessage("Choisir un vin"),
        "menu_wine_for": m30,
        "menu_wine_remove":
            MessageLookupByLibrary.simpleMessage("Retirer le vin"),
        "menu_wine_whole_cellar":
            MessageLookupByLibrary.simpleMessage("Toute ma cave"),
        "nav_discover": MessageLookupByLibrary.simpleMessage("Découvrir"),
        "nav_menus": MessageLookupByLibrary.simpleMessage("Menus"),
        "nav_recipes": MessageLookupByLibrary.simpleMessage("Recettes"),
        "nav_shopping": MessageLookupByLibrary.simpleMessage("Courses"),
        "new_button": MessageLookupByLibrary.simpleMessage("Nouveau"),
        "new_ingredient_title":
            MessageLookupByLibrary.simpleMessage("Nouvel ingrédient"),
        "new_recipe_name":
            MessageLookupByLibrary.simpleMessage("Nouvelle recette"),
        "new_recipe_step":
            MessageLookupByLibrary.simpleMessage("Nouvelle étape"),
        "new_tag_category": MessageLookupByLibrary.simpleMessage("Catégorie"),
        "new_tag_name": MessageLookupByLibrary.simpleMessage("Nom"),
        "new_tag_title": MessageLookupByLibrary.simpleMessage("Nouveau tag"),
        "no_recipe":
            MessageLookupByLibrary.simpleMessage("Aucune recette disponible"),
        "no_tag": MessageLookupByLibrary.simpleMessage("notag"),
        "offline_alert_description": MessageLookupByLibrary.simpleMessage(
            "Veux-tu passer en mode hors-ligne ? Les modifications seront synchronisée dès que le réseau est de retour."),
        "offline_alert_title":
            MessageLookupByLibrary.simpleMessage("Hors-ligne"),
        "offline_refused_toast": MessageLookupByLibrary.simpleMessage(
            "Attends le retour du réseau ou tente de te connecter à un autre serveur."),
        "ok": MessageLookupByLibrary.simpleMessage("OK"),
        "onboarding_books_desc": MessageLookupByLibrary.simpleMessage(
            "Organisez vos recettes dans des livres. Créez-en plusieurs pour différentes occasions : quotidien, fêtes, voyages..."),
        "onboarding_books_title":
            MessageLookupByLibrary.simpleMessage("Les Livres"),
        "onboarding_next": MessageLookupByLibrary.simpleMessage("Suivant"),
        "onboarding_ready_desc": MessageLookupByLibrary.simpleMessage(
            "Choisissez votre langue et commencez à cuisiner !"),
        "onboarding_ready_title":
            MessageLookupByLibrary.simpleMessage("C\'est parti !"),
        "onboarding_recipes_desc": MessageLookupByLibrary.simpleMessage(
            "Ajoutez vos recettes avec ingrédients, étapes de préparation, photos et commentaires."),
        "onboarding_recipes_title":
            MessageLookupByLibrary.simpleMessage("Les Recettes"),
        "onboarding_sharing_desc": MessageLookupByLibrary.simpleMessage(
            "Partagez vos livres avec vos proches. Choisissez les droits de chaque collaborateur : lecture, écriture ou administration."),
        "onboarding_sharing_title":
            MessageLookupByLibrary.simpleMessage("Le Partage"),
        "onboarding_skip": MessageLookupByLibrary.simpleMessage("Passer"),
        "onboarding_start": MessageLookupByLibrary.simpleMessage("Commencer"),
        "outdated_version_banner": MessageLookupByLibrary.simpleMessage(
            "Ta version de l\'application est obsolète. Mets-la à jour pour continuer à utiliser toutes les fonctionnalités."),
        "outdated_version_download":
            MessageLookupByLibrary.simpleMessage("Télécharger la mise à jour"),
        "outdated_version_login_blocked": MessageLookupByLibrary.simpleMessage(
            "Mets l\'application à jour pour te connecter."),
        "page_not_found":
            MessageLookupByLibrary.simpleMessage("Page introuvable"),
        "popup_delete_description_as_collaborator":
            MessageLookupByLibrary.simpleMessage(
                "Es-tu sûr de vouloir supprimer "),
        "popup_delete_description_as_owner":
            MessageLookupByLibrary.simpleMessage("Veux-tu vraiment supprimer "),
        "popup_delete_description_user_warning":
            MessageLookupByLibrary.simpleMessage(
                " pour tous les utilisateurs ?"),
        "popup_delete_for_all": MessageLookupByLibrary.simpleMessage(
            " ainsi que toutes ses recettes pour tous les utilisateurs ?"),
        "popup_delete_ownership_warning": MessageLookupByLibrary.simpleMessage(
            "Tu n\'es pas propriétaire du livre."),
        "popup_delete_title": MessageLookupByLibrary.simpleMessage("Supprimer"),
        "popup_loose_data_1": MessageLookupByLibrary.simpleMessage(
            "Tu pourrais perdre des données. Merci d\'utiliser le bouton"),
        "popup_loose_data_2": MessageLookupByLibrary.simpleMessage(
            "pour sauvegarder ton travail.\n"),
        "popup_loose_data_3": MessageLookupByLibrary.simpleMessage(
            "Veux tu vraiment quitter sans sauvegarder ?"),
        "popup_loose_data_title":
            MessageLookupByLibrary.simpleMessage("Quitter sans sauvegarder"),
        "popup_quit_description":
            MessageLookupByLibrary.simpleMessage("Veux-tu vraiment quitter "),
        "popup_quit_title": MessageLookupByLibrary.simpleMessage("Quitter"),
        "popup_remove_image_description": MessageLookupByLibrary.simpleMessage(
            "Veux-tu vraiment supprimer cette image ?"),
        "popup_remove_user_description": MessageLookupByLibrary.simpleMessage(
            "Veux-tu vraiment retirer l\'accès à "),
        "popup_remove_user_title":
            MessageLookupByLibrary.simpleMessage("Retirer"),
        "privacy_contact_unavailable": MessageLookupByLibrary.simpleMessage(
            "(adresse affichée une fois connecté au serveur)"),
        "privacy_controller": m31,
        "privacy_controller_title":
            MessageLookupByLibrary.simpleMessage("Responsable du traitement"),
        "privacy_data": MessageLookupByLibrary.simpleMessage(
            "Compte : nom, adresse email, mot de passe (stocké haché, jamais en clair).\nContenu : livres, recettes, photos, commentaires, tags et ingrédients, favoris, listes de courses, menus, rayons et demandes d\'accès.\nCave à vin (si tu l\'importes) : copie en lecture seule des vins en stock de ta cave PLOC (nom, millésime, couleur, appellation, apogée, emplacement). Ni producteurs, ni achats, ni dégustations.\nTechnique : journaux du serveur (dont adresse IP et date des requêtes)."),
        "privacy_data_title":
            MessageLookupByLibrary.simpleMessage("Données traitées"),
        "privacy_intro": MessageLookupByLibrary.simpleMessage(
            "Cuicuisine est une application de livres de recettes hébergée sur un serveur personnel. Cette page explique quelles données sont traitées, pourquoi, et comment exercer tes droits."),
        "privacy_purpose": MessageLookupByLibrary.simpleMessage(
            "Ces données servent uniquement à faire fonctionner le service : synchroniser tes recettes entre tes appareils, les partager avec les personnes que tu invites, vérifier ton email et récupérer ton mot de passe. Base légale : l\'exécution du service que tu demandes en créant un compte (article 6.1.b du RGPD). Aucune publicité, aucun traceur, aucune revente."),
        "privacy_purpose_title":
            MessageLookupByLibrary.simpleMessage("Finalités et base légale"),
        "privacy_read_policy": MessageLookupByLibrary.simpleMessage(
            "Lire la politique de confidentialité"),
        "privacy_recipients": MessageLookupByLibrary.simpleMessage(
            "Les personnes avec qui tu partages un livre, une liste ou un menu voient ce contenu. Les emails (code de vérification, mot de passe oublié) sont envoyés via Gmail (Google), qui agit comme sous-traitant et peut les traiter aux États-Unis, dans le cadre du Data Privacy Framework UE–États-Unis. Le serveur et ses sauvegardes sont hébergés en France."),
        "privacy_recipients_title":
            MessageLookupByLibrary.simpleMessage("Destinataires"),
        "privacy_registration_notice": MessageLookupByLibrary.simpleMessage(
            "En créant un compte, tu acceptes que tes données soient traitées comme décrit dans la politique de confidentialité."),
        "privacy_retention": MessageLookupByLibrary.simpleMessage(
            "Compte et contenu : jusqu\'à la suppression de ton compte.\nJournaux du serveur : 30 jours.\nCodes de vérification et de récupération : 15 minutes, effacés au plus tard après une heure.\nSauvegardes : les 15 dernières, les plus anciennes sont effacées.\nSession : déconnexion après 90 jours sans utilisation, et sur tes autres appareils quand tu changes ton mot de passe."),
        "privacy_retention_title":
            MessageLookupByLibrary.simpleMessage("Durées de conservation"),
        "privacy_rights": MessageLookupByLibrary.simpleMessage(
            "Tu peux à tout moment :\n• consulter et télécharger tes données (Compte → Télécharger mes données) ;\n• corriger ton nom (Compte) ;\n• supprimer ton compte et tes données (Compte → Supprimer mon compte). Les livres, listes et menus partagés que tu possèdes sont transmis à un autre membre ; ceux que personne d\'autre n\'utilise sont supprimés. Tes commentaires sont anonymisés.\nPour toute autre demande (rectification de l\'email, opposition, limitation, question), écris au contact ci-dessus. Tu peux aussi adresser une réclamation à la CNIL (www.cnil.fr)."),
        "privacy_rights_title":
            MessageLookupByLibrary.simpleMessage("Tes droits"),
        "privacy_security": MessageLookupByLibrary.simpleMessage(
            "Connexion chiffrée (HTTPS), email et mot de passe chiffrés en plus lors de la connexion, mots de passe hachés (bcrypt). Sur ton appareil, les données sont effacées à la déconnexion."),
        "privacy_security_title":
            MessageLookupByLibrary.simpleMessage("Sécurité"),
        "privacy_title":
            MessageLookupByLibrary.simpleMessage("Confidentialité"),
        "privacy_updated": MessageLookupByLibrary.simpleMessage(
            "Dernière mise à jour : 1er décembre 2026"),
        "profile_offline": MessageLookupByLibrary.simpleMessage("Hors ligne"),
        "profile_online": MessageLookupByLibrary.simpleMessage("En ligne"),
        "recipe_edition_ingredients_title":
            MessageLookupByLibrary.simpleMessage("Édition des ingrédients"),
        "recipe_edition_new_name":
            MessageLookupByLibrary.simpleMessage("Nouveau nom"),
        "recipe_edition_tags_title":
            MessageLookupByLibrary.simpleMessage("Édition des tags"),
        "recipe_edition_time_title":
            MessageLookupByLibrary.simpleMessage("Édition du temps"),
        "recipe_edition_update":
            MessageLookupByLibrary.simpleMessage("Mise à jour"),
        "recipe_menu_cart":
            MessageLookupByLibrary.simpleMessage("Ajouter au panier"),
        "recipe_menu_copy_to_book":
            MessageLookupByLibrary.simpleMessage("Copier dans"),
        "recipe_menu_export_to_pdf":
            MessageLookupByLibrary.simpleMessage("Exporter en pdf"),
        "recipe_menu_remove": MessageLookupByLibrary.simpleMessage("Supprimer"),
        "recipe_menu_share":
            MessageLookupByLibrary.simpleMessage("Copier le lien"),
        "recipe_no_wine_action": MessageLookupByLibrary.simpleMessage(
            "Ne pas proposer de vin pour cette recette"),
        "recipe_no_wine_done": MessageLookupByLibrary.simpleMessage(
            "Plus de vin proposé pour cette recette. Tu peux le réactiver en mode édition."),
        "recipe_page_book_picker_title":
            MessageLookupByLibrary.simpleMessage("Quels livres"),
        "recipe_wine_switch": MessageLookupByLibrary.simpleMessage(
            "Proposer des vins avec cette recette"),
        "recipe_wine_switch_help": MessageLookupByLibrary.simpleMessage(
            "Désactive-le pour les recettes qui ne demandent pas de vin (sauce, pâte, salade de fruits…)."),
        "registration": MessageLookupByLibrary.simpleMessage("Inscription"),
        "registration_code_button":
            MessageLookupByLibrary.simpleMessage("Valider"),
        "registration_code_invalid":
            MessageLookupByLibrary.simpleMessage("Code invalide ou expiré."),
        "registration_code_label":
            MessageLookupByLibrary.simpleMessage("Code reçu par email"),
        "registration_code_sent": m32,
        "registration_code_title":
            MessageLookupByLibrary.simpleMessage("Vérifie ton email"),
        "registration_code_too_many": MessageLookupByLibrary.simpleMessage(
            "Trop de codes demandés : attends une minute avant de réessayer."),
        "registration_email_exists": MessageLookupByLibrary.simpleMessage(
            "Un compte existe déjà avec cette adresse email."),
        "registration_failed": MessageLookupByLibrary.simpleMessage(
            "L\'inscription a échoué, réessaie plus tard."),
        "registration_password_invalid": MessageLookupByLibrary.simpleMessage(
            "Le mot de passe ne respecte pas les règles de sécurité."),
        "remind_me": MessageLookupByLibrary.simpleMessage("Me le rappeler"),
        "remove_account":
            MessageLookupByLibrary.simpleMessage("Supprimer mon compte"),
        "remove_account_agreement": MessageLookupByLibrary.simpleMessage(
            "En cliquant sur le bouton ci-dessous vous acceptez la suppression définitive de toutes vos données, aussi bien locales que cloud. Les personnes avec qui vous partagez vos livres n\'y auront plus accès."),
        "remove_account_method": MessageLookupByLibrary.simpleMessage(
            "Confirme ton email afin de supprimer ton compte définitivement."),
        "remove_button": MessageLookupByLibrary.simpleMessage("Supprimer"),
        "search": MessageLookupByLibrary.simpleMessage("Recherche"),
        "search_all_books":
            MessageLookupByLibrary.simpleMessage("Tous les livres"),
        "search_this_book": MessageLookupByLibrary.simpleMessage("Ce livre"),
        "select_a_recipe":
            MessageLookupByLibrary.simpleMessage("Sélectionne une recette"),
        "settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
        "shopping_add_aisle":
            MessageLookupByLibrary.simpleMessage("Nouveau rayon"),
        "shopping_add_item_hint": MessageLookupByLibrary.simpleMessage(
            "Ajouter un article (ex : 2 kg de pommes)"),
        "shopping_add_to_list": MessageLookupByLibrary.simpleMessage(
            "Ajouter à la liste de courses"),
        "shopping_add_to_list_button": m33,
        "shopping_added": m34,
        "shopping_aisle": MessageLookupByLibrary.simpleMessage("Rayon"),
        "shopping_aisle_name":
            MessageLookupByLibrary.simpleMessage("Nom du rayon"),
        "shopping_aisles_title": MessageLookupByLibrary.simpleMessage("Rayons"),
        "shopping_clear":
            MessageLookupByLibrary.simpleMessage("Vider la liste"),
        "shopping_clear_confirm": MessageLookupByLibrary.simpleMessage(
            "Retirer tous les articles de la liste ?"),
        "shopping_csv_exported":
            MessageLookupByLibrary.simpleMessage("Liste exportée"),
        "shopping_csv_header": MessageLookupByLibrary.simpleMessage(
            "Rayon;Article;Quantité;Unité;Coché;Recettes"),
        "shopping_delete_aisle_confirm": m35,
        "shopping_delete_list":
            MessageLookupByLibrary.simpleMessage("Supprimer la liste"),
        "shopping_delete_list_confirm": m36,
        "shopping_edit_item":
            MessageLookupByLibrary.simpleMessage("Modifier l\'article"),
        "shopping_empty":
            MessageLookupByLibrary.simpleMessage("La liste est vide."),
        "shopping_export_csv":
            MessageLookupByLibrary.simpleMessage("Exporter en CSV"),
        "shopping_from_recipes": m37,
        "shopping_group_by_aisle":
            MessageLookupByLibrary.simpleMessage("Grouper par rayon"),
        "shopping_in_cart":
            MessageLookupByLibrary.simpleMessage("Dans le panier"),
        "shopping_item_deleted":
            MessageLookupByLibrary.simpleMessage("Article supprimé"),
        "shopping_item_name": MessageLookupByLibrary.simpleMessage("Article"),
        "shopping_items_count": m38,
        "shopping_join":
            MessageLookupByLibrary.simpleMessage("Rejoindre une liste"),
        "shopping_join_confirm": MessageLookupByLibrary.simpleMessage(
            "Rejoindre cette liste de courses ? Tu pourras la consulter et la modifier."),
        "shopping_join_failed": MessageLookupByLibrary.simpleMessage(
            "Impossible de rejoindre la liste. Vérifie le lien et ta connexion."),
        "shopping_join_hint":
            MessageLookupByLibrary.simpleMessage("Lien ou code de la liste"),
        "shopping_joined": m39,
        "shopping_leave":
            MessageLookupByLibrary.simpleMessage("Quitter la liste"),
        "shopping_leave_confirm": m40,
        "shopping_list":
            MessageLookupByLibrary.simpleMessage("Liste des courses"),
        "shopping_list_name":
            MessageLookupByLibrary.simpleMessage("Nom de la liste"),
        "shopping_manage_aisles":
            MessageLookupByLibrary.simpleMessage("Gérer les rayons"),
        "shopping_my_lists": MessageLookupByLibrary.simpleMessage("Mes listes"),
        "shopping_new_list":
            MessageLookupByLibrary.simpleMessage("Nouvelle liste"),
        "shopping_no_list_offline": MessageLookupByLibrary.simpleMessage(
            "Connecte-toi au serveur pour créer ta liste de courses."),
        "shopping_no_writable_list": MessageLookupByLibrary.simpleMessage(
            "Aucune liste disponible. Ouvre les listes de courses une fois connecté pour créer la tienne."),
        "shopping_personal_list":
            MessageLookupByLibrary.simpleMessage("Ma liste"),
        "shopping_remove_checked":
            MessageLookupByLibrary.simpleMessage("Retirer les articles cochés"),
        "shopping_rename": MessageLookupByLibrary.simpleMessage("Renommer"),
        "shopping_reset_aisles": MessageLookupByLibrary.simpleMessage(
            "Revenir aux rayons par défaut"),
        "shopping_reset_aisles_confirm": MessageLookupByLibrary.simpleMessage(
            "Remplacer tes rayons par ceux par défaut ? Les rayons déjà choisis pour tes ingrédients sont conservés."),
        "shopping_servings": MessageLookupByLibrary.simpleMessage("Pour"),
        "shopping_share":
            MessageLookupByLibrary.simpleMessage("Partager la liste"),
        "shopping_share_description": MessageLookupByLibrary.simpleMessage(
            "Les personnes qui ouvrent ce lien rejoignent la liste et peuvent la modifier."),
        "shopping_sort_alpha":
            MessageLookupByLibrary.simpleMessage("Trier de A à Z"),
        "shopping_title":
            MessageLookupByLibrary.simpleMessage("Listes de courses"),
        "shopping_undo": MessageLookupByLibrary.simpleMessage("Annuler"),
        "shopping_unit_conflict_description": MessageLookupByLibrary.simpleMessage(
            "Ces ingrédients sont déjà dans la liste avec une autre unité. Choisis s\'il faut les convertir et les additionner, ou les garder sur une ligne séparée."),
        "shopping_unit_conflict_existing": m41,
        "shopping_unit_conflict_merge": m42,
        "shopping_unit_conflict_separate":
            MessageLookupByLibrary.simpleMessage("Ligne séparée"),
        "shopping_unit_conflict_title":
            MessageLookupByLibrary.simpleMessage("Unités différentes"),
        "sign_out_popup_description": MessageLookupByLibrary.simpleMessage(
            "Veux-tu vraiment te déconnecter ?"),
        "sign_out_popup_title":
            MessageLookupByLibrary.simpleMessage("Déconnexion"),
        "sort_name_asc": MessageLookupByLibrary.simpleMessage("Nom (A → Z)"),
        "sort_name_desc": MessageLookupByLibrary.simpleMessage("Nom (Z → A)"),
        "sort_time_asc":
            MessageLookupByLibrary.simpleMessage("Plus rapides d\'abord"),
        "sort_time_desc":
            MessageLookupByLibrary.simpleMessage("Plus longues d\'abord"),
        "sort_updated_asc":
            MessageLookupByLibrary.simpleMessage("Modifiées il y a longtemps"),
        "sort_updated_desc":
            MessageLookupByLibrary.simpleMessage("Modifiées récemment"),
        "step_edition_hint":
            MessageLookupByLibrary.simpleMessage("Décris l\'étape ici..."),
        "step_edition_title": MessageLookupByLibrary.simpleMessage("Étape"),
        "steps_edition_title": MessageLookupByLibrary.simpleMessage("Étapes"),
        "steps_widget_step": MessageLookupByLibrary.simpleMessage("Étape"),
        "steps_widget_title": MessageLookupByLibrary.simpleMessage("Étapes"),
        "sync_failed_conflict": m43,
        "sync_failed_not_authorized": m44,
        "sync_failed_not_found": m45,
        "sync_pushed": m46,
        "sync_requeued": m47,
        "synchronization_queue":
            MessageLookupByLibrary.simpleMessage("File d\'attente: "),
        "synchronization_status":
            MessageLookupByLibrary.simpleMessage("État: "),
        "synchronization_status_failure":
            MessageLookupByLibrary.simpleMessage("État inconnu"),
        "synchronization_status_need_sync":
            MessageLookupByLibrary.simpleMessage("Synchronisation nécessaire"),
        "synchronization_status_title":
            MessageLookupByLibrary.simpleMessage("État de la synchronisation"),
        "synchronization_status_up_to_date":
            MessageLookupByLibrary.simpleMessage("À jour"),
        "synchronizing":
            MessageLookupByLibrary.simpleMessage("Synchronisation en cours..."),
        "tag_category_other": MessageLookupByLibrary.simpleMessage("Autres"),
        "tag_delete_used_confirm": MessageLookupByLibrary.simpleMessage(
            "Veux-tu quand même le supprimer ?"),
        "tag_delete_used_warning": m48,
        "time_minutes_abr": MessageLookupByLibrary.simpleMessage("min"),
        "time_widget_cooking": MessageLookupByLibrary.simpleMessage("Cuisson"),
        "time_widget_preparation":
            MessageLookupByLibrary.simpleMessage("Préparation"),
        "time_widget_text": MessageLookupByLibrary.simpleMessage("Temps"),
        "time_widget_total": MessageLookupByLibrary.simpleMessage("Total"),
        "time_widget_waiting": MessageLookupByLibrary.simpleMessage("Attente"),
        "title": MessageLookupByLibrary.simpleMessage("Cuicuisine"),
        "understood": MessageLookupByLibrary.simpleMessage("J\'ai compris"),
        "unit_cap": MessageLookupByLibrary.simpleMessage("bouchon"),
        "unit_cup": MessageLookupByLibrary.simpleMessage("tasse"),
        "unit_drop": MessageLookupByLibrary.simpleMessage("goutte"),
        "unit_pinch": MessageLookupByLibrary.simpleMessage("pincée"),
        "unit_tbs": MessageLookupByLibrary.simpleMessage("cas"),
        "unit_tsp": MessageLookupByLibrary.simpleMessage("cac"),
        "weak_password":
            MessageLookupByLibrary.simpleMessage("Mot de passe trop simple"),
        "wrong_password":
            MessageLookupByLibrary.simpleMessage("Mauvais mot de passe"),
        "wrong_user":
            MessageLookupByLibrary.simpleMessage("Utilisateur non reconnu"),
        "you_are_offline":
            MessageLookupByLibrary.simpleMessage("Tu es hors ligne")
      };
}
