// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Cuicuisine`
  String get title {
    return Intl.message(
      'Cuicuisine',
      name: 'title',
      desc: '',
      args: [],
    );
  }

  /// `Hors-ligne`
  String get offline_alert_title {
    return Intl.message(
      'Hors-ligne',
      name: 'offline_alert_title',
      desc: '',
      args: [],
    );
  }

  /// `Veux-tu passer en mode hors-ligne ? Les modifications seront synchronisée dès que le réseau est de retour.`
  String get offline_alert_description {
    return Intl.message(
      'Veux-tu passer en mode hors-ligne ? Les modifications seront synchronisée dès que le réseau est de retour.',
      name: 'offline_alert_description',
      desc: '',
      args: [],
    );
  }

  /// `Attends le retour du réseau ou tente de te connecter à un autre serveur.`
  String get offline_refused_toast {
    return Intl.message(
      'Attends le retour du réseau ou tente de te connecter à un autre serveur.',
      name: 'offline_refused_toast',
      desc: '',
      args: [],
    );
  }

  /// `Attends d'être en ligne pour pouvoir te connecter.`
  String get connexion_needed {
    return Intl.message(
      'Attends d\'être en ligne pour pouvoir te connecter.',
      name: 'connexion_needed',
      desc: '',
      args: [],
    );
  }

  /// `Cette action nécessite une connexion.`
  String get connexion_needed2 {
    return Intl.message(
      'Cette action nécessite une connexion.',
      name: 'connexion_needed2',
      desc: '',
      args: [],
    );
  }

  /// `Choisis un livre !`
  String get book_choice {
    return Intl.message(
      'Choisis un livre !',
      name: 'book_choice',
      desc: '',
      args: [],
    );
  }

  /// `Aucune recette disponible`
  String get no_recipe {
    return Intl.message(
      'Aucune recette disponible',
      name: 'no_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Ajoute un livre !`
  String get add_book {
    return Intl.message(
      'Ajoute un livre !',
      name: 'add_book',
      desc: '',
      args: [],
    );
  }

  /// `Erreur de chargement`
  String get loading_error {
    return Intl.message(
      'Erreur de chargement',
      name: 'loading_error',
      desc: '',
      args: [],
    );
  }

  /// `Filtres`
  String get filter_button {
    return Intl.message(
      'Filtres',
      name: 'filter_button',
      desc: '',
      args: [],
    );
  }

  /// `Filtres actifs`
  String get filter_active {
    return Intl.message(
      'Filtres actifs',
      name: 'filter_active',
      desc: '',
      args: [],
    );
  }

  /// `Aucun filtre actif`
  String get filter_none_active {
    return Intl.message(
      'Aucun filtre actif',
      name: 'filter_none_active',
      desc: '',
      args: [],
    );
  }

  /// `Réinitialiser`
  String get filter_reset {
    return Intl.message(
      'Réinitialiser',
      name: 'filter_reset',
      desc: '',
      args: [],
    );
  }

  /// `Favoris uniquement`
  String get filter_fav_only {
    return Intl.message(
      'Favoris uniquement',
      name: 'filter_fav_only',
      desc: '',
      args: [],
    );
  }

  /// `Moins de`
  String get filter_time_less {
    return Intl.message(
      'Moins de',
      name: 'filter_time_less',
      desc: '',
      args: [],
    );
  }

  /// `Plus de`
  String get filter_time_more {
    return Intl.message(
      'Plus de',
      name: 'filter_time_more',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =0{Aucune recette} =1{Voir 1 recette} other{Voir {count} recettes}}`
  String filter_show_results(num count) {
    return Intl.plural(
      count,
      zero: 'Aucune recette',
      one: 'Voir 1 recette',
      other: 'Voir $count recettes',
      name: 'filter_show_results',
      desc: '',
      args: [count],
    );
  }

  /// `Nom (A → Z)`
  String get sort_name_asc {
    return Intl.message(
      'Nom (A → Z)',
      name: 'sort_name_asc',
      desc: '',
      args: [],
    );
  }

  /// `Nom (Z → A)`
  String get sort_name_desc {
    return Intl.message(
      'Nom (Z → A)',
      name: 'sort_name_desc',
      desc: '',
      args: [],
    );
  }

  /// `Plus rapides d'abord`
  String get sort_time_asc {
    return Intl.message(
      'Plus rapides d\'abord',
      name: 'sort_time_asc',
      desc: '',
      args: [],
    );
  }

  /// `Plus longues d'abord`
  String get sort_time_desc {
    return Intl.message(
      'Plus longues d\'abord',
      name: 'sort_time_desc',
      desc: '',
      args: [],
    );
  }

  /// `Modifiées récemment`
  String get sort_updated_desc {
    return Intl.message(
      'Modifiées récemment',
      name: 'sort_updated_desc',
      desc: '',
      args: [],
    );
  }

  /// `Modifiées il y a longtemps`
  String get sort_updated_asc {
    return Intl.message(
      'Modifiées il y a longtemps',
      name: 'sort_updated_asc',
      desc: '',
      args: [],
    );
  }

  /// `Favoris`
  String get filter_fav {
    return Intl.message(
      'Favoris',
      name: 'filter_fav',
      desc: '',
      args: [],
    );
  }

  /// `Temps`
  String get filter_time {
    return Intl.message(
      'Temps',
      name: 'filter_time',
      desc: '',
      args: [],
    );
  }

  /// `Ingrédients`
  String get filter_ingredients {
    return Intl.message(
      'Ingrédients',
      name: 'filter_ingredients',
      desc: '',
      args: [],
    );
  }

  /// `Tags`
  String get filter_tags {
    return Intl.message(
      'Tags',
      name: 'filter_tags',
      desc: '',
      args: [],
    );
  }

  /// `Ajouter`
  String get add_button {
    return Intl.message(
      'Ajouter',
      name: 'add_button',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau`
  String get new_button {
    return Intl.message(
      'Nouveau',
      name: 'new_button',
      desc: '',
      args: [],
    );
  }

  /// `Rejoindre`
  String get join_button {
    return Intl.message(
      'Rejoindre',
      name: 'join_button',
      desc: '',
      args: [],
    );
  }

  /// `Recherche`
  String get search {
    return Intl.message(
      'Recherche',
      name: 'search',
      desc: '',
      args: [],
    );
  }

  /// `Liste des courses`
  String get shopping_list {
    return Intl.message(
      'Liste des courses',
      name: 'shopping_list',
      desc: '',
      args: [],
    );
  }

  /// `Paramètres`
  String get settings {
    return Intl.message(
      'Paramètres',
      name: 'settings',
      desc: '',
      args: [],
    );
  }

  /// `Compte`
  String get account {
    return Intl.message(
      'Compte',
      name: 'account',
      desc: '',
      args: [],
    );
  }

  /// `Modifier le nom`
  String get account_edit_name {
    return Intl.message(
      'Modifier le nom',
      name: 'account_edit_name',
      desc: '',
      args: [],
    );
  }

  /// `Nom`
  String get account_name_label {
    return Intl.message(
      'Nom',
      name: 'account_name_label',
      desc: '',
      args: [],
    );
  }

  /// `Temps`
  String get time_widget_text {
    return Intl.message(
      'Temps',
      name: 'time_widget_text',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get time_widget_total {
    return Intl.message(
      'Total',
      name: 'time_widget_total',
      desc: '',
      args: [],
    );
  }

  /// `Préparation`
  String get time_widget_preparation {
    return Intl.message(
      'Préparation',
      name: 'time_widget_preparation',
      desc: '',
      args: [],
    );
  }

  /// `Attente`
  String get time_widget_waiting {
    return Intl.message(
      'Attente',
      name: 'time_widget_waiting',
      desc: '',
      args: [],
    );
  }

  /// `Cuisson`
  String get time_widget_cooking {
    return Intl.message(
      'Cuisson',
      name: 'time_widget_cooking',
      desc: '',
      args: [],
    );
  }

  /// `min`
  String get time_minutes_abr {
    return Intl.message(
      'min',
      name: 'time_minutes_abr',
      desc: '',
      args: [],
    );
  }

  /// `Ingrédients`
  String get ingredient_widget_title {
    return Intl.message(
      'Ingrédients',
      name: 'ingredient_widget_title',
      desc: '',
      args: [],
    );
  }

  /// `Personnes`
  String get ingredient_widget_quantity_type {
    return Intl.message(
      'Personnes',
      name: 'ingredient_widget_quantity_type',
      desc: '',
      args: [],
    );
  }

  /// `Type de quantité`
  String get ingredient_quantity_type_dialog_name {
    return Intl.message(
      'Type de quantité',
      name: 'ingredient_quantity_type_dialog_name',
      desc: '',
      args: [],
    );
  }

  /// `Type`
  String get ingredient_quantity_type_dialog_label {
    return Intl.message(
      'Type',
      name: 'ingredient_quantity_type_dialog_label',
      desc: '',
      args: [],
    );
  }

  /// `Coefficient multiplicateur`
  String get ingredient_proportion_coeff {
    return Intl.message(
      'Coefficient multiplicateur',
      name: 'ingredient_proportion_coeff',
      desc: '',
      args: [],
    );
  }

  /// `Copier le lien`
  String get recipe_menu_share {
    return Intl.message(
      'Copier le lien',
      name: 'recipe_menu_share',
      desc: '',
      args: [],
    );
  }

  /// `Ajouter au panier`
  String get recipe_menu_cart {
    return Intl.message(
      'Ajouter au panier',
      name: 'recipe_menu_cart',
      desc: '',
      args: [],
    );
  }

  /// `Copier dans`
  String get recipe_menu_copy_to_book {
    return Intl.message(
      'Copier dans',
      name: 'recipe_menu_copy_to_book',
      desc: '',
      args: [],
    );
  }

  /// `Exporter en pdf`
  String get recipe_menu_export_to_pdf {
    return Intl.message(
      'Exporter en pdf',
      name: 'recipe_menu_export_to_pdf',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer`
  String get recipe_menu_remove {
    return Intl.message(
      'Supprimer',
      name: 'recipe_menu_remove',
      desc: '',
      args: [],
    );
  }

  /// `Nouvelle recette`
  String get new_recipe_name {
    return Intl.message(
      'Nouvelle recette',
      name: 'new_recipe_name',
      desc: '',
      args: [],
    );
  }

  /// `Nouvelle étape`
  String get new_recipe_step {
    return Intl.message(
      'Nouvelle étape',
      name: 'new_recipe_step',
      desc: '',
      args: [],
    );
  }

  /// `Étapes`
  String get steps_widget_title {
    return Intl.message(
      'Étapes',
      name: 'steps_widget_title',
      desc: '',
      args: [],
    );
  }

  /// `Étape`
  String get steps_widget_step {
    return Intl.message(
      'Étape',
      name: 'steps_widget_step',
      desc: '',
      args: [],
    );
  }

  /// `cac`
  String get unit_tsp {
    return Intl.message(
      'cac',
      name: 'unit_tsp',
      desc: '',
      args: [],
    );
  }

  /// `cas`
  String get unit_tbs {
    return Intl.message(
      'cas',
      name: 'unit_tbs',
      desc: '',
      args: [],
    );
  }

  /// `tasse`
  String get unit_cup {
    return Intl.message(
      'tasse',
      name: 'unit_cup',
      desc: '',
      args: [],
    );
  }

  /// `bouchon`
  String get unit_cap {
    return Intl.message(
      'bouchon',
      name: 'unit_cap',
      desc: '',
      args: [],
    );
  }

  /// `pincée`
  String get unit_pinch {
    return Intl.message(
      'pincée',
      name: 'unit_pinch',
      desc: '',
      args: [],
    );
  }

  /// `goutte`
  String get unit_drop {
    return Intl.message(
      'goutte',
      name: 'unit_drop',
      desc: '',
      args: [],
    );
  }

  /// `Changer de thème`
  String get general_settings_theme {
    return Intl.message(
      'Changer de thème',
      name: 'general_settings_theme',
      desc: '',
      args: [],
    );
  }

  /// `Changer la langue`
  String get general_settings_language {
    return Intl.message(
      'Changer la langue',
      name: 'general_settings_language',
      desc: '',
      args: [],
    );
  }

  /// `Garder l'écran allumé`
  String get general_settings_awake {
    return Intl.message(
      'Garder l\'écran allumé',
      name: 'general_settings_awake',
      desc: '',
      args: [],
    );
  }

  /// `Déconnexion`
  String get general_settings_signout {
    return Intl.message(
      'Déconnexion',
      name: 'general_settings_signout',
      desc: '',
      args: [],
    );
  }

  /// `Exporter mes livres`
  String get general_settings_export {
    return Intl.message(
      'Exporter mes livres',
      name: 'general_settings_export',
      desc: '',
      args: [],
    );
  }

  /// `Importer des livres`
  String get general_settings_import {
    return Intl.message(
      'Importer des livres',
      name: 'general_settings_import',
      desc: '',
      args: [],
    );
  }

  /// `Adresse serveur`
  String get general_settings_server {
    return Intl.message(
      'Adresse serveur',
      name: 'general_settings_server',
      desc: '',
      args: [],
    );
  }

  /// `État de la synchronisation`
  String get general_settings_synchronization {
    return Intl.message(
      'État de la synchronisation',
      name: 'general_settings_synchronization',
      desc: '',
      args: [],
    );
  }

  /// `Crédits`
  String get general_settings_credits {
    return Intl.message(
      'Crédits',
      name: 'general_settings_credits',
      desc: '',
      args: [],
    );
  }

  /// `Crédits`
  String get credits_title {
    return Intl.message(
      'Crédits',
      name: 'credits_title',
      desc: '',
      args: [],
    );
  }

  /// `Licence`
  String get credits_license_label {
    return Intl.message(
      'Licence',
      name: 'credits_license_label',
      desc: '',
      args: [],
    );
  }

  /// `Développé par`
  String get credits_developed_by {
    return Intl.message(
      'Développé par',
      name: 'credits_developed_by',
      desc: '',
      args: [],
    );
  }

  /// `Bibliothèques open-source utilisées`
  String get credits_plugins_title {
    return Intl.message(
      'Bibliothèques open-source utilisées',
      name: 'credits_plugins_title',
      desc: '',
      args: [],
    );
  }

  /// `Accords mets-vins`
  String get credits_wine_pairing_title {
    return Intl.message(
      'Accords mets-vins',
      name: 'credits_wine_pairing_title',
      desc: '',
      args: [],
    );
  }

  /// `Modifier`
  String get edit {
    return Intl.message(
      'Modifier',
      name: 'edit',
      desc: '',
      args: [],
    );
  }

  /// `État de la synchronisation`
  String get synchronization_status_title {
    return Intl.message(
      'État de la synchronisation',
      name: 'synchronization_status_title',
      desc: '',
      args: [],
    );
  }

  /// `À jour`
  String get synchronization_status_up_to_date {
    return Intl.message(
      'À jour',
      name: 'synchronization_status_up_to_date',
      desc: '',
      args: [],
    );
  }

  /// `Synchronisation nécessaire`
  String get synchronization_status_need_sync {
    return Intl.message(
      'Synchronisation nécessaire',
      name: 'synchronization_status_need_sync',
      desc: '',
      args: [],
    );
  }

  /// `Synchronisation en cours...`
  String get synchronizing {
    return Intl.message(
      'Synchronisation en cours...',
      name: 'synchronizing',
      desc: '',
      args: [],
    );
  }

  /// `État: `
  String get synchronization_status {
    return Intl.message(
      'État: ',
      name: 'synchronization_status',
      desc: '',
      args: [],
    );
  }

  /// `Ta version de l'application est obsolète. Mets-la à jour pour continuer à utiliser toutes les fonctionnalités.`
  String get outdated_version_banner {
    return Intl.message(
      'Ta version de l\'application est obsolète. Mets-la à jour pour continuer à utiliser toutes les fonctionnalités.',
      name: 'outdated_version_banner',
      desc: '',
      args: [],
    );
  }

  /// `Télécharger la mise à jour`
  String get outdated_version_download {
    return Intl.message(
      'Télécharger la mise à jour',
      name: 'outdated_version_download',
      desc: '',
      args: [],
    );
  }

  /// `Mets l'application à jour pour te connecter.`
  String get outdated_version_login_blocked {
    return Intl.message(
      'Mets l\'application à jour pour te connecter.',
      name: 'outdated_version_login_blocked',
      desc: '',
      args: [],
    );
  }

  /// `Version {version}`
  String app_version(Object version) {
    return Intl.message(
      'Version $version',
      name: 'app_version',
      desc: '',
      args: [version],
    );
  }

  /// `Vérifier les mises à jour`
  String get app_update_check {
    return Intl.message(
      'Vérifier les mises à jour',
      name: 'app_update_check',
      desc: '',
      args: [],
    );
  }

  /// `Vérification…`
  String get app_update_checking {
    return Intl.message(
      'Vérification…',
      name: 'app_update_checking',
      desc: '',
      args: [],
    );
  }

  /// `Tu as la dernière version`
  String get app_up_to_date {
    return Intl.message(
      'Tu as la dernière version',
      name: 'app_up_to_date',
      desc: '',
      args: [],
    );
  }

  /// `Nouvelle version disponible : {version}`
  String app_update_available(Object version) {
    return Intl.message(
      'Nouvelle version disponible : $version',
      name: 'app_update_available',
      desc: '',
      args: [version],
    );
  }

  /// `Une nouvelle version de l'application est disponible ({version}).`
  String app_update_banner(Object version) {
    return Intl.message(
      'Une nouvelle version de l\'application est disponible ($version).',
      name: 'app_update_banner',
      desc: '',
      args: [version],
    );
  }

  /// `Impossible de joindre le serveur pour vérifier les mises à jour.`
  String get app_update_check_failed {
    return Intl.message(
      'Impossible de joindre le serveur pour vérifier les mises à jour.',
      name: 'app_update_check_failed',
      desc: '',
      args: [],
    );
  }

  /// `Plus tard`
  String get app_update_later {
    return Intl.message(
      'Plus tard',
      name: 'app_update_later',
      desc: '',
      args: [],
    );
  }

  /// `Télécharger l'application Android`
  String get auth_download_apk {
    return Intl.message(
      'Télécharger l\'application Android',
      name: 'auth_download_apk',
      desc: '',
      args: [],
    );
  }

  /// `État inconnu`
  String get synchronization_status_failure {
    return Intl.message(
      'État inconnu',
      name: 'synchronization_status_failure',
      desc: '',
      args: [],
    );
  }

  /// `File d'attente: `
  String get synchronization_queue {
    return Intl.message(
      'File d\'attente: ',
      name: 'synchronization_queue',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer mon compte`
  String get remove_account {
    return Intl.message(
      'Supprimer mon compte',
      name: 'remove_account',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer`
  String get remove_button {
    return Intl.message(
      'Supprimer',
      name: 'remove_button',
      desc: '',
      args: [],
    );
  }

  /// `Confirme ton email afin de supprimer ton compte définitivement.`
  String get remove_account_method {
    return Intl.message(
      'Confirme ton email afin de supprimer ton compte définitivement.',
      name: 'remove_account_method',
      desc: '',
      args: [],
    );
  }

  /// `En cliquant sur le bouton ci-dessous vous acceptez la suppression définitive de toutes vos données, aussi bien locales que cloud. Les personnes avec qui vous partagez vos livres n'y auront plus accès.`
  String get remove_account_agreement {
    return Intl.message(
      'En cliquant sur le bouton ci-dessous vous acceptez la suppression définitive de toutes vos données, aussi bien locales que cloud. Les personnes avec qui vous partagez vos livres n\'y auront plus accès.',
      name: 'remove_account_agreement',
      desc: '',
      args: [],
    );
  }

  /// `Déconnexion`
  String get sign_out_popup_title {
    return Intl.message(
      'Déconnexion',
      name: 'sign_out_popup_title',
      desc: '',
      args: [],
    );
  }

  /// `Veux-tu vraiment te déconnecter ?`
  String get sign_out_popup_description {
    return Intl.message(
      'Veux-tu vraiment te déconnecter ?',
      name: 'sign_out_popup_description',
      desc: '',
      args: [],
    );
  }

  /// `e-mail`
  String get auth_email_label {
    return Intl.message(
      'e-mail',
      name: 'auth_email_label',
      desc: '',
      args: [],
    );
  }

  /// `Mot de passe`
  String get auth_password_label {
    return Intl.message(
      'Mot de passe',
      name: 'auth_password_label',
      desc: '',
      args: [],
    );
  }

  /// `Code`
  String get auth_code_label {
    return Intl.message(
      'Code',
      name: 'auth_code_label',
      desc: '',
      args: [],
    );
  }

  /// `Longueur > `
  String get auth_password_req_len {
    return Intl.message(
      'Longueur > ',
      name: 'auth_password_req_len',
      desc: '',
      args: [],
    );
  }

  /// `Caractères min/maj `
  String get auth_password_req_uplow {
    return Intl.message(
      'Caractères min/maj ',
      name: 'auth_password_req_uplow',
      desc: '',
      args: [],
    );
  }

  /// `Chiffres`
  String get auth_password_req_digit {
    return Intl.message(
      'Chiffres',
      name: 'auth_password_req_digit',
      desc: '',
      args: [],
    );
  }

  /// `Caractères spéciaux`
  String get auth_password_req_sepcial {
    return Intl.message(
      'Caractères spéciaux',
      name: 'auth_password_req_sepcial',
      desc: '',
      args: [],
    );
  }

  /// `Connexion`
  String get auth_connexion {
    return Intl.message(
      'Connexion',
      name: 'auth_connexion',
      desc: '',
      args: [],
    );
  }

  /// `Suivant`
  String get auth_next {
    return Intl.message(
      'Suivant',
      name: 'auth_next',
      desc: '',
      args: [],
    );
  }

  /// `Pas encore de compte ?`
  String get auth_register {
    return Intl.message(
      'Pas encore de compte ?',
      name: 'auth_register',
      desc: '',
      args: [],
    );
  }

  /// `Prénom`
  String get auth_register_name {
    return Intl.message(
      'Prénom',
      name: 'auth_register_name',
      desc: '',
      args: [],
    );
  }

  /// `Nom`
  String get auth_register_lastname {
    return Intl.message(
      'Nom',
      name: 'auth_register_lastname',
      desc: '',
      args: [],
    );
  }

  /// `Mot de passe oublié`
  String get auth_forgotten_password {
    return Intl.message(
      'Mot de passe oublié',
      name: 'auth_forgotten_password',
      desc: '',
      args: [],
    );
  }

  /// `Entre ton email pour obtenir le code de renouvellement du mot de passe`
  String get auth_forgotten_password_method {
    return Intl.message(
      'Entre ton email pour obtenir le code de renouvellement du mot de passe',
      name: 'auth_forgotten_password_method',
      desc: '',
      args: [],
    );
  }

  /// `Obtenir le code par email`
  String get auth_renewal_link {
    return Intl.message(
      'Obtenir le code par email',
      name: 'auth_renewal_link',
      desc: '',
      args: [],
    );
  }

  /// `Email envoyé`
  String get auth_renewal_email_sent {
    return Intl.message(
      'Email envoyé',
      name: 'auth_renewal_email_sent',
      desc: '',
      args: [],
    );
  }

  /// `Changement mdp`
  String get change_password {
    return Intl.message(
      'Changement mdp',
      name: 'change_password',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau mot de passe`
  String get change_password_label_new {
    return Intl.message(
      'Nouveau mot de passe',
      name: 'change_password_label_new',
      desc: '',
      args: [],
    );
  }

  /// `Un problème est survenu, essaie à nouveau.`
  String get change_password_issue {
    return Intl.message(
      'Un problème est survenu, essaie à nouveau.',
      name: 'change_password_issue',
      desc: '',
      args: [],
    );
  }

  /// `Annuler`
  String get cancel {
    return Intl.message(
      'Annuler',
      name: 'cancel',
      desc: '',
      args: [],
    );
  }

  /// `Désactiver`
  String get disable {
    return Intl.message(
      'Désactiver',
      name: 'disable',
      desc: '',
      args: [],
    );
  }

  /// `OK`
  String get ok {
    return Intl.message(
      'OK',
      name: 'ok',
      desc: '',
      args: [],
    );
  }

  /// `J'ai compris`
  String get understood {
    return Intl.message(
      'J\'ai compris',
      name: 'understood',
      desc: '',
      args: [],
    );
  }

  /// `Me le rappeler`
  String get remind_me {
    return Intl.message(
      'Me le rappeler',
      name: 'remind_me',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer`
  String get popup_delete_title {
    return Intl.message(
      'Supprimer',
      name: 'popup_delete_title',
      desc: '',
      args: [],
    );
  }

  /// `Veux-tu vraiment supprimer `
  String get popup_delete_description_as_owner {
    return Intl.message(
      'Veux-tu vraiment supprimer ',
      name: 'popup_delete_description_as_owner',
      desc: '',
      args: [],
    );
  }

  /// `Tu n'es pas propriétaire du livre.`
  String get popup_delete_ownership_warning {
    return Intl.message(
      'Tu n\'es pas propriétaire du livre.',
      name: 'popup_delete_ownership_warning',
      desc: '',
      args: [],
    );
  }

  /// `Es-tu sûr de vouloir supprimer `
  String get popup_delete_description_as_collaborator {
    return Intl.message(
      'Es-tu sûr de vouloir supprimer ',
      name: 'popup_delete_description_as_collaborator',
      desc: '',
      args: [],
    );
  }

  /// ` pour tous les utilisateurs ?`
  String get popup_delete_description_user_warning {
    return Intl.message(
      ' pour tous les utilisateurs ?',
      name: 'popup_delete_description_user_warning',
      desc: '',
      args: [],
    );
  }

  /// ` ainsi que toutes ses recettes pour tous les utilisateurs ?`
  String get popup_delete_for_all {
    return Intl.message(
      ' ainsi que toutes ses recettes pour tous les utilisateurs ?',
      name: 'popup_delete_for_all',
      desc: '',
      args: [],
    );
  }

  /// `Quitter`
  String get popup_quit_title {
    return Intl.message(
      'Quitter',
      name: 'popup_quit_title',
      desc: '',
      args: [],
    );
  }

  /// `Veux-tu vraiment quitter `
  String get popup_quit_description {
    return Intl.message(
      'Veux-tu vraiment quitter ',
      name: 'popup_quit_description',
      desc: '',
      args: [],
    );
  }

  /// `Retirer`
  String get popup_remove_user_title {
    return Intl.message(
      'Retirer',
      name: 'popup_remove_user_title',
      desc: '',
      args: [],
    );
  }

  /// `Veux-tu vraiment retirer l'accès à `
  String get popup_remove_user_description {
    return Intl.message(
      'Veux-tu vraiment retirer l\'accès à ',
      name: 'popup_remove_user_description',
      desc: '',
      args: [],
    );
  }

  /// `Veux-tu vraiment supprimer cette image ?`
  String get popup_remove_image_description {
    return Intl.message(
      'Veux-tu vraiment supprimer cette image ?',
      name: 'popup_remove_image_description',
      desc: '',
      args: [],
    );
  }

  /// `Quitter sans sauvegarder`
  String get popup_loose_data_title {
    return Intl.message(
      'Quitter sans sauvegarder',
      name: 'popup_loose_data_title',
      desc: '',
      args: [],
    );
  }

  /// `Tu pourrais perdre des données. Merci d'utiliser le bouton`
  String get popup_loose_data_1 {
    return Intl.message(
      'Tu pourrais perdre des données. Merci d\'utiliser le bouton',
      name: 'popup_loose_data_1',
      desc: '',
      args: [],
    );
  }

  /// `pour sauvegarder ton travail.\n`
  String get popup_loose_data_2 {
    return Intl.message(
      'pour sauvegarder ton travail.\n',
      name: 'popup_loose_data_2',
      desc: '',
      args: [],
    );
  }

  /// `Veux tu vraiment quitter sans sauvegarder ?`
  String get popup_loose_data_3 {
    return Intl.message(
      'Veux tu vraiment quitter sans sauvegarder ?',
      name: 'popup_loose_data_3',
      desc: '',
      args: [],
    );
  }

  /// `Partager un livre`
  String get info_share_book_title {
    return Intl.message(
      'Partager un livre',
      name: 'info_share_book_title',
      desc: '',
      args: [],
    );
  }

  /// `Tu t'apprêtes à partager ce livre.`
  String get info_share_book_description1 {
    return Intl.message(
      'Tu t\'apprêtes à partager ce livre.',
      name: 'info_share_book_description1',
      desc: '',
      args: [],
    );
  }

  /// `Par défaut, les collaborateurs pourront seulement voir les recettes.`
  String get info_share_book_description2 {
    return Intl.message(
      'Par défaut, les collaborateurs pourront seulement voir les recettes.',
      name: 'info_share_book_description2',
      desc: '',
      args: [],
    );
  }

  /// `Tu peux leur accorder plus de droits ou leurs retirer l'accès à tout moment depuis les paramètres utilisateurs ci-dessous.`
  String get info_share_book_description_owner {
    return Intl.message(
      'Tu peux leur accorder plus de droits ou leurs retirer l\'accès à tout moment depuis les paramètres utilisateurs ci-dessous.',
      name: 'info_share_book_description_owner',
      desc: '',
      args: [],
    );
  }

  /// `Le propriétaire du livre peut leur accorder plus de droits ou leurs retirer l'accès à tout moment.`
  String get info_share_book_description_collaborator {
    return Intl.message(
      'Le propriétaire du livre peut leur accorder plus de droits ou leurs retirer l\'accès à tout moment.',
      name: 'info_share_book_description_collaborator',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau livre`
  String get book_creation_title {
    return Intl.message(
      'Nouveau livre',
      name: 'book_creation_title',
      desc: '',
      args: [],
    );
  }

  /// `Nom`
  String get book_creation_name {
    return Intl.message(
      'Nom',
      name: 'book_creation_name',
      desc: '',
      args: [],
    );
  }

  /// `Rejoindre un livre`
  String get book_join_title {
    return Intl.message(
      'Rejoindre un livre',
      name: 'book_join_title',
      desc: '',
      args: [],
    );
  }

  /// `ID du livre`
  String get book_join_uid {
    return Intl.message(
      'ID du livre',
      name: 'book_join_uid',
      desc: '',
      args: [],
    );
  }

  /// `Scan ID`
  String get book_join_scan {
    return Intl.message(
      'Scan ID',
      name: 'book_join_scan',
      desc: '',
      args: [],
    );
  }

  /// `Livre est déjà accessible`
  String get book_already_accessible {
    return Intl.message(
      'Livre est déjà accessible',
      name: 'book_already_accessible',
      desc: '',
      args: [],
    );
  }

  /// `Renommer le livre`
  String get book_rename_title {
    return Intl.message(
      'Renommer le livre',
      name: 'book_rename_title',
      desc: '',
      args: [],
    );
  }

  /// `Paramètres du livre`
  String get book_settings_page_title {
    return Intl.message(
      'Paramètres du livre',
      name: 'book_settings_page_title',
      desc: '',
      args: [],
    );
  }

  /// `Renommer`
  String get book_settings_rename {
    return Intl.message(
      'Renommer',
      name: 'book_settings_rename',
      desc: '',
      args: [],
    );
  }

  /// `Tags`
  String get book_settings_tags {
    return Intl.message(
      'Tags',
      name: 'book_settings_tags',
      desc: '',
      args: [],
    );
  }

  /// `Ingrédients`
  String get book_settings_ingredients {
    return Intl.message(
      'Ingrédients',
      name: 'book_settings_ingredients',
      desc: '',
      args: [],
    );
  }

  /// `Partager`
  String get book_settings_share {
    return Intl.message(
      'Partager',
      name: 'book_settings_share',
      desc: '',
      args: [],
    );
  }

  /// `Partager avec lien`
  String get book_settings_share_link {
    return Intl.message(
      'Partager avec lien',
      name: 'book_settings_share_link',
      desc: '',
      args: [],
    );
  }

  /// `Partager avec code QR`
  String get book_settings_share_qr {
    return Intl.message(
      'Partager avec code QR',
      name: 'book_settings_share_qr',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer`
  String get book_settings_remove {
    return Intl.message(
      'Supprimer',
      name: 'book_settings_remove',
      desc: '',
      args: [],
    );
  }

  /// `Quitter`
  String get book_settings_quit {
    return Intl.message(
      'Quitter',
      name: 'book_settings_quit',
      desc: '',
      args: [],
    );
  }

  /// `Utilisateurs`
  String get book_settings_users {
    return Intl.message(
      'Utilisateurs',
      name: 'book_settings_users',
      desc: '',
      args: [],
    );
  }

  /// `Ajoute le livre `
  String get book_settings_share_content1 {
    return Intl.message(
      'Ajoute le livre ',
      name: 'book_settings_share_content1',
      desc: '',
      args: [],
    );
  }

  /// ` à `
  String get book_settings_share_content2 {
    return Intl.message(
      ' à ',
      name: 'book_settings_share_content2',
      desc: '',
      args: [],
    );
  }

  /// `Une connexion internet est nécessaire pour éditer les droits utilisateur.`
  String get book_settings_need_online {
    return Intl.message(
      'Une connexion internet est nécessaire pour éditer les droits utilisateur.',
      name: 'book_settings_need_online',
      desc: '',
      args: [],
    );
  }

  /// `Quels livres`
  String get recipe_page_book_picker_title {
    return Intl.message(
      'Quels livres',
      name: 'recipe_page_book_picker_title',
      desc: '',
      args: [],
    );
  }

  /// `Mise à jour`
  String get recipe_edition_update {
    return Intl.message(
      'Mise à jour',
      name: 'recipe_edition_update',
      desc: '',
      args: [],
    );
  }

  /// `Édition du temps`
  String get recipe_edition_time_title {
    return Intl.message(
      'Édition du temps',
      name: 'recipe_edition_time_title',
      desc: '',
      args: [],
    );
  }

  /// `Édition des tags`
  String get recipe_edition_tags_title {
    return Intl.message(
      'Édition des tags',
      name: 'recipe_edition_tags_title',
      desc: '',
      args: [],
    );
  }

  /// `Édition des ingrédients`
  String get recipe_edition_ingredients_title {
    return Intl.message(
      'Édition des ingrédients',
      name: 'recipe_edition_ingredients_title',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau nom`
  String get recipe_edition_new_name {
    return Intl.message(
      'Nouveau nom',
      name: 'recipe_edition_new_name',
      desc: '',
      args: [],
    );
  }

  /// `qté`
  String get ingredient_quantity_edition {
    return Intl.message(
      'qté',
      name: 'ingredient_quantity_edition',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau tag`
  String get new_tag_title {
    return Intl.message(
      'Nouveau tag',
      name: 'new_tag_title',
      desc: '',
      args: [],
    );
  }

  /// `Nom`
  String get new_tag_name {
    return Intl.message(
      'Nom',
      name: 'new_tag_name',
      desc: '',
      args: [],
    );
  }

  /// `Catégorie`
  String get new_tag_category {
    return Intl.message(
      'Catégorie',
      name: 'new_tag_category',
      desc: '',
      args: [],
    );
  }

  /// `notag`
  String get no_tag {
    return Intl.message(
      'notag',
      name: 'no_tag',
      desc: '',
      args: [],
    );
  }

  /// `Nouvel ingrédient`
  String get new_ingredient_title {
    return Intl.message(
      'Nouvel ingrédient',
      name: 'new_ingredient_title',
      desc: '',
      args: [],
    );
  }

  /// `Ingrédient`
  String get ingredient_edition_title {
    return Intl.message(
      'Ingrédient',
      name: 'ingredient_edition_title',
      desc: '',
      args: [],
    );
  }

  /// `Nom`
  String get ingredient_name {
    return Intl.message(
      'Nom',
      name: 'ingredient_name',
      desc: '',
      args: [],
    );
  }

  /// `Densité`
  String get ingredient_density {
    return Intl.message(
      'Densité',
      name: 'ingredient_density',
      desc: '',
      args: [],
    );
  }

  /// `Avancé`
  String get ingredient_advanced {
    return Intl.message(
      'Avancé',
      name: 'ingredient_advanced',
      desc: '',
      args: [],
    );
  }

  /// `Quantité`
  String get ingredient_quantity {
    return Intl.message(
      'Quantité',
      name: 'ingredient_quantity',
      desc: '',
      args: [],
    );
  }

  /// `Unité`
  String get ingredient_unit {
    return Intl.message(
      'Unité',
      name: 'ingredient_unit',
      desc: '',
      args: [],
    );
  }

  /// `Densité de l'ingrédient mise à jour`
  String get ingredient_density_updated {
    return Intl.message(
      'Densité de l\'ingrédient mise à jour',
      name: 'ingredient_density_updated',
      desc: '',
      args: [],
    );
  }

  /// `Créer un nouveau BookIngredient`
  String get ingredient_create_new_book_ingredient {
    return Intl.message(
      'Créer un nouveau BookIngredient',
      name: 'ingredient_create_new_book_ingredient',
      desc: '',
      args: [],
    );
  }

  /// `Réinitialiser`
  String get ingredient_reset_overrides {
    return Intl.message(
      'Réinitialiser',
      name: 'ingredient_reset_overrides',
      desc: '',
      args: [],
    );
  }

  /// `Recette liée`
  String get ingredient_linked_recipe {
    return Intl.message(
      'Recette liée',
      name: 'ingredient_linked_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Aucune : touche pour lier une recette (ex. ta pâte brisée)`
  String get ingredient_linked_recipe_none {
    return Intl.message(
      'Aucune : touche pour lier une recette (ex. ta pâte brisée)',
      name: 'ingredient_linked_recipe_none',
      desc: '',
      args: [],
    );
  }

  /// `Recette d'un livre auquel tu n'as pas accès`
  String get ingredient_linked_recipe_locked {
    return Intl.message(
      'Recette d\'un livre auquel tu n\'as pas accès',
      name: 'ingredient_linked_recipe_locked',
      desc: '',
      args: [],
    );
  }

  /// `Lier à « {name} » ?`
  String ingredient_link_suggestion(Object name) {
    return Intl.message(
      'Lier à « $name » ?',
      name: 'ingredient_link_suggestion',
      desc: '',
      args: [name],
    );
  }

  /// `Retirer le lien`
  String get ingredient_unlink_recipe {
    return Intl.message(
      'Retirer le lien',
      name: 'ingredient_unlink_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Voir la recette`
  String get ingredient_open_recipe {
    return Intl.message(
      'Voir la recette',
      name: 'ingredient_open_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Recette à lier`
  String get ingredient_pick_recipe {
    return Intl.message(
      'Recette à lier',
      name: 'ingredient_pick_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Suggestions`
  String get ingredient_recipe_suggestions {
    return Intl.message(
      'Suggestions',
      name: 'ingredient_recipe_suggestions',
      desc: '',
      args: [],
    );
  }

  /// `Cet ingrédient renvoie à une recette d'un livre auquel tu n'as pas accès. Tu peux demander à son propriétaire l'accès en lecture à ce livre : tu verras alors toutes ses recettes, dont celle-ci.`
  String get ingredient_locked_description {
    return Intl.message(
      'Cet ingrédient renvoie à une recette d\'un livre auquel tu n\'as pas accès. Tu peux demander à son propriétaire l\'accès en lecture à ce livre : tu verras alors toutes ses recettes, dont celle-ci.',
      name: 'ingredient_locked_description',
      desc: '',
      args: [],
    );
  }

  /// `Sélectionne un ingrédient existant ou crée-en un nouveau`
  String get ingredient_select_or_create {
    return Intl.message(
      'Sélectionne un ingrédient existant ou crée-en un nouveau',
      name: 'ingredient_select_or_create',
      desc: '',
      args: [],
    );
  }

  /// `Modifier l'ingrédient maître`
  String get book_ingredient_edition_title {
    return Intl.message(
      'Modifier l\'ingrédient maître',
      name: 'book_ingredient_edition_title',
      desc: '',
      args: [],
    );
  }

  /// `Modifier l'ingrédient maître`
  String get ingredient_edit_book_ingredient {
    return Intl.message(
      'Modifier l\'ingrédient maître',
      name: 'ingredient_edit_book_ingredient',
      desc: '',
      args: [],
    );
  }

  /// `Ingrédients maîtres`
  String get book_ingredients_title {
    return Intl.message(
      'Ingrédients maîtres',
      name: 'book_ingredients_title',
      desc: '',
      args: [],
    );
  }

  /// `Mode fusion`
  String get book_ingredients_merge_mode {
    return Intl.message(
      'Mode fusion',
      name: 'book_ingredients_merge_mode',
      desc: '',
      args: [],
    );
  }

  /// `Fusionner la sélection`
  String get book_ingredients_merge {
    return Intl.message(
      'Fusionner la sélection',
      name: 'book_ingredients_merge',
      desc: '',
      args: [],
    );
  }

  /// `Quel ingrédient conserver ?`
  String get book_ingredients_merge_keep {
    return Intl.message(
      'Quel ingrédient conserver ?',
      name: 'book_ingredients_merge_keep',
      desc: '',
      args: [],
    );
  }

  /// `Aucun ingrédient`
  String get book_ingredients_empty {
    return Intl.message(
      'Aucun ingrédient',
      name: 'book_ingredients_empty',
      desc: '',
      args: [],
    );
  }

  /// `Autres`
  String get tag_category_other {
    return Intl.message(
      'Autres',
      name: 'tag_category_other',
      desc: '',
      args: [],
    );
  }

  /// `Ce tag est utilisé dans {count} recette(s) ("{name}"). La suppression le retirera de toutes ces recettes.`
  String tag_delete_used_warning(Object count, Object name) {
    return Intl.message(
      'Ce tag est utilisé dans $count recette(s) ("$name"). La suppression le retirera de toutes ces recettes.',
      name: 'tag_delete_used_warning',
      desc: '',
      args: [count, name],
    );
  }

  /// `Veux-tu quand même le supprimer ?`
  String get tag_delete_used_confirm {
    return Intl.message(
      'Veux-tu quand même le supprimer ?',
      name: 'tag_delete_used_confirm',
      desc: '',
      args: [],
    );
  }

  /// `Étapes`
  String get steps_edition_title {
    return Intl.message(
      'Étapes',
      name: 'steps_edition_title',
      desc: '',
      args: [],
    );
  }

  /// `Étape`
  String get step_edition_title {
    return Intl.message(
      'Étape',
      name: 'step_edition_title',
      desc: '',
      args: [],
    );
  }

  /// `Décris l'étape ici...`
  String get step_edition_hint {
    return Intl.message(
      'Décris l\'étape ici...',
      name: 'step_edition_hint',
      desc: '',
      args: [],
    );
  }

  /// `Photos`
  String get images_edition_title {
    return Intl.message(
      'Photos',
      name: 'images_edition_title',
      desc: '',
      args: [],
    );
  }

  /// `Le nom est vide`
  String get error_name_empty {
    return Intl.message(
      'Le nom est vide',
      name: 'error_name_empty',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau livre`
  String get book_add_dialog_title {
    return Intl.message(
      'Nouveau livre',
      name: 'book_add_dialog_title',
      desc: '',
      args: [],
    );
  }

  /// `Veux-tu créer un nouveau livre ou rejoindre un existant ?`
  String get book_add_dialog_description {
    return Intl.message(
      'Veux-tu créer un nouveau livre ou rejoindre un existant ?',
      name: 'book_add_dialog_description',
      desc: '',
      args: [],
    );
  }

  /// `Commentaires`
  String get comment_widget_title {
    return Intl.message(
      'Commentaires',
      name: 'comment_widget_title',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau commentaire`
  String get comment_widget_new {
    return Intl.message(
      'Nouveau commentaire',
      name: 'comment_widget_new',
      desc: '',
      args: [],
    );
  }

  /// `Veux-tu vraiment supprimer ce commentaire ?`
  String get comment_remove_description {
    return Intl.message(
      'Veux-tu vraiment supprimer ce commentaire ?',
      name: 'comment_remove_description',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer un commentaire`
  String get comment_remove_title {
    return Intl.message(
      'Supprimer un commentaire',
      name: 'comment_remove_title',
      desc: '',
      args: [],
    );
  }

  /// `Inscription`
  String get registration {
    return Intl.message(
      'Inscription',
      name: 'registration',
      desc: '',
      args: [],
    );
  }

  /// `Mauvais mot de passe`
  String get wrong_password {
    return Intl.message(
      'Mauvais mot de passe',
      name: 'wrong_password',
      desc: '',
      args: [],
    );
  }

  /// `Utilisateur non reconnu`
  String get wrong_user {
    return Intl.message(
      'Utilisateur non reconnu',
      name: 'wrong_user',
      desc: '',
      args: [],
    );
  }

  /// `Utilisateur déjà existant`
  String get existing_user {
    return Intl.message(
      'Utilisateur déjà existant',
      name: 'existing_user',
      desc: '',
      args: [],
    );
  }

  /// `Mot de passe trop simple`
  String get weak_password {
    return Intl.message(
      'Mot de passe trop simple',
      name: 'weak_password',
      desc: '',
      args: [],
    );
  }

  /// `J'ai perdu mon mot de passe`
  String get lost_password {
    return Intl.message(
      'J\'ai perdu mon mot de passe',
      name: 'lost_password',
      desc: '',
      args: [],
    );
  }

  /// `Page introuvable`
  String get page_not_found {
    return Intl.message(
      'Page introuvable',
      name: 'page_not_found',
      desc: '',
      args: [],
    );
  }

  /// `Les Livres`
  String get onboarding_books_title {
    return Intl.message(
      'Les Livres',
      name: 'onboarding_books_title',
      desc: '',
      args: [],
    );
  }

  /// `Organisez vos recettes dans des livres. Créez-en plusieurs pour différentes occasions : quotidien, fêtes, voyages...`
  String get onboarding_books_desc {
    return Intl.message(
      'Organisez vos recettes dans des livres. Créez-en plusieurs pour différentes occasions : quotidien, fêtes, voyages...',
      name: 'onboarding_books_desc',
      desc: '',
      args: [],
    );
  }

  /// `Les Recettes`
  String get onboarding_recipes_title {
    return Intl.message(
      'Les Recettes',
      name: 'onboarding_recipes_title',
      desc: '',
      args: [],
    );
  }

  /// `Ajoutez vos recettes avec ingrédients, étapes de préparation, photos et commentaires.`
  String get onboarding_recipes_desc {
    return Intl.message(
      'Ajoutez vos recettes avec ingrédients, étapes de préparation, photos et commentaires.',
      name: 'onboarding_recipes_desc',
      desc: '',
      args: [],
    );
  }

  /// `Le Partage`
  String get onboarding_sharing_title {
    return Intl.message(
      'Le Partage',
      name: 'onboarding_sharing_title',
      desc: '',
      args: [],
    );
  }

  /// `Partagez vos livres avec vos proches. Choisissez les droits de chaque collaborateur : lecture, écriture ou administration.`
  String get onboarding_sharing_desc {
    return Intl.message(
      'Partagez vos livres avec vos proches. Choisissez les droits de chaque collaborateur : lecture, écriture ou administration.',
      name: 'onboarding_sharing_desc',
      desc: '',
      args: [],
    );
  }

  /// `C'est parti !`
  String get onboarding_ready_title {
    return Intl.message(
      'C\'est parti !',
      name: 'onboarding_ready_title',
      desc: '',
      args: [],
    );
  }

  /// `Choisissez votre langue et commencez à cuisiner !`
  String get onboarding_ready_desc {
    return Intl.message(
      'Choisissez votre langue et commencez à cuisiner !',
      name: 'onboarding_ready_desc',
      desc: '',
      args: [],
    );
  }

  /// `Suivant`
  String get onboarding_next {
    return Intl.message(
      'Suivant',
      name: 'onboarding_next',
      desc: '',
      args: [],
    );
  }

  /// `Passer`
  String get onboarding_skip {
    return Intl.message(
      'Passer',
      name: 'onboarding_skip',
      desc: '',
      args: [],
    );
  }

  /// `Commencer`
  String get onboarding_start {
    return Intl.message(
      'Commencer',
      name: 'onboarding_start',
      desc: '',
      args: [],
    );
  }

  /// `Recette introuvable. Vérifie que tu as bien accès à ce livre.`
  String get deeplink_recipe_not_found {
    return Intl.message(
      'Recette introuvable. Vérifie que tu as bien accès à ce livre.',
      name: 'deeplink_recipe_not_found',
      desc: '',
      args: [],
    );
  }

  /// `Sélectionne une recette`
  String get select_a_recipe {
    return Intl.message(
      'Sélectionne une recette',
      name: 'select_a_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Nouvelle recette`
  String get add_recipe_new {
    return Intl.message(
      'Nouvelle recette',
      name: 'add_recipe_new',
      desc: '',
      args: [],
    );
  }

  /// `Importer depuis un site`
  String get add_recipe_import {
    return Intl.message(
      'Importer depuis un site',
      name: 'add_recipe_import',
      desc: '',
      args: [],
    );
  }

  /// `Importer une recette`
  String get import_title {
    return Intl.message(
      'Importer une recette',
      name: 'import_title',
      desc: '',
      args: [],
    );
  }

  /// `Lien de la recette (Marmiton, 750g…)`
  String get import_url_hint {
    return Intl.message(
      'Lien de la recette (Marmiton, 750g…)',
      name: 'import_url_hint',
      desc: '',
      args: [],
    );
  }

  /// `Coller`
  String get import_paste {
    return Intl.message(
      'Coller',
      name: 'import_paste',
      desc: '',
      args: [],
    );
  }

  /// `Analyser`
  String get import_analyze {
    return Intl.message(
      'Analyser',
      name: 'import_analyze',
      desc: '',
      args: [],
    );
  }

  /// `Impossible de joindre le serveur.`
  String get import_error_offline {
    return Intl.message(
      'Impossible de joindre le serveur.',
      name: 'import_error_offline',
      desc: '',
      args: [],
    );
  }

  /// `Ce lien n'est pas valide.`
  String get import_error_invalid_url {
    return Intl.message(
      'Ce lien n\'est pas valide.',
      name: 'import_error_invalid_url',
      desc: '',
      args: [],
    );
  }

  /// `Impossible de charger la page.`
  String get import_error_fetch_failed {
    return Intl.message(
      'Impossible de charger la page.',
      name: 'import_error_fetch_failed',
      desc: '',
      args: [],
    );
  }

  /// `Aucune recette trouvée sur cette page.`
  String get import_error_no_recipe {
    return Intl.message(
      'Aucune recette trouvée sur cette page.',
      name: 'import_error_no_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Erreur du serveur, réessaie plus tard.`
  String get import_error_server {
    return Intl.message(
      'Erreur du serveur, réessaie plus tard.',
      name: 'import_error_server',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =0{Aucune étape} =1{1 étape} other{{count} étapes}}`
  String import_steps_count(num count) {
    return Intl.plural(
      count,
      zero: 'Aucune étape',
      one: '1 étape',
      other: '$count étapes',
      name: 'import_steps_count',
      desc: '',
      args: [count],
    );
  }

  /// `Nouvel ingrédient : {name}`
  String import_line_new(Object name) {
    return Intl.message(
      'Nouvel ingrédient : $name',
      name: 'import_line_new',
      desc: '',
      args: [name],
    );
  }

  /// `Ignoré`
  String get import_line_ignored {
    return Intl.message(
      'Ignoré',
      name: 'import_line_ignored',
      desc: '',
      args: [],
    );
  }

  /// `Choisis un ingrédient`
  String get import_line_unresolved {
    return Intl.message(
      'Choisis un ingrédient',
      name: 'import_line_unresolved',
      desc: '',
      args: [],
    );
  }

  /// `Unité « {unit} » non gérée`
  String import_unsupported_unit(Object unit) {
    return Intl.message(
      'Unité « $unit » non gérée',
      name: 'import_unsupported_unit',
      desc: '',
      args: [unit],
    );
  }

  /// `Créer « {name} »`
  String import_create(Object name) {
    return Intl.message(
      'Créer « $name »',
      name: 'import_create',
      desc: '',
      args: [name],
    );
  }

  /// `Ignorer cette ligne`
  String get import_ignore {
    return Intl.message(
      'Ignorer cette ligne',
      name: 'import_ignore',
      desc: '',
      args: [],
    );
  }

  /// `Importer la recette`
  String get import_save {
    return Intl.message(
      'Importer la recette',
      name: 'import_save',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 ingrédient à choisir} other{{count} ingrédients à choisir}}`
  String import_remaining(num count) {
    return Intl.plural(
      count,
      one: '1 ingrédient à choisir',
      other: '$count ingrédients à choisir',
      name: 'import_remaining',
      desc: '',
      args: [count],
    );
  }

  /// `Copier dans « {book} »`
  String copy_title(Object book) {
    return Intl.message(
      'Copier dans « $book »',
      name: 'copy_title',
      desc: '',
      args: [book],
    );
  }

  /// `Chaque ingrédient est associé à un ingrédient du livre de destination : un ingrédient existant du même nom, sinon un nouvel ingrédient. Touche une ligne pour changer.`
  String get copy_intro {
    return Intl.message(
      'Chaque ingrédient est associé à un ingrédient du livre de destination : un ingrédient existant du même nom, sinon un nouvel ingrédient. Touche une ligne pour changer.',
      name: 'copy_intro',
      desc: '',
      args: [],
    );
  }

  /// `Copier la recette`
  String get copy_save {
    return Intl.message(
      'Copier la recette',
      name: 'copy_save',
      desc: '',
      args: [],
    );
  }

  /// `Ingrédient inconnu`
  String get copy_unknown_ingredient {
    return Intl.message(
      'Ingrédient inconnu',
      name: 'copy_unknown_ingredient',
      desc: '',
      args: [],
    );
  }

  /// `Listes de courses`
  String get shopping_title {
    return Intl.message(
      'Listes de courses',
      name: 'shopping_title',
      desc: '',
      args: [],
    );
  }

  /// `Ma liste`
  String get shopping_personal_list {
    return Intl.message(
      'Ma liste',
      name: 'shopping_personal_list',
      desc: '',
      args: [],
    );
  }

  /// `Mes listes`
  String get shopping_my_lists {
    return Intl.message(
      'Mes listes',
      name: 'shopping_my_lists',
      desc: '',
      args: [],
    );
  }

  /// `Partagées avec moi`
  String get common_shared_with_me {
    return Intl.message(
      'Partagées avec moi',
      name: 'common_shared_with_me',
      desc: '',
      args: [],
    );
  }

  /// `Nouvelle liste`
  String get shopping_new_list {
    return Intl.message(
      'Nouvelle liste',
      name: 'shopping_new_list',
      desc: '',
      args: [],
    );
  }

  /// `Nom de la liste`
  String get shopping_list_name {
    return Intl.message(
      'Nom de la liste',
      name: 'shopping_list_name',
      desc: '',
      args: [],
    );
  }

  /// `Renommer`
  String get shopping_rename {
    return Intl.message(
      'Renommer',
      name: 'shopping_rename',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer la liste`
  String get shopping_delete_list {
    return Intl.message(
      'Supprimer la liste',
      name: 'shopping_delete_list',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer « {name} » et tous ses articles ?`
  String shopping_delete_list_confirm(Object name) {
    return Intl.message(
      'Supprimer « $name » et tous ses articles ?',
      name: 'shopping_delete_list_confirm',
      desc: '',
      args: [name],
    );
  }

  /// `{count, plural, =0{Rien à acheter} =1{1 article à acheter} other{{count} articles à acheter}}`
  String shopping_items_count(num count) {
    return Intl.plural(
      count,
      zero: 'Rien à acheter',
      one: '1 article à acheter',
      other: '$count articles à acheter',
      name: 'shopping_items_count',
      desc: '',
      args: [count],
    );
  }

  /// `Connecte-toi au serveur pour créer ta liste de courses.`
  String get shopping_no_list_offline {
    return Intl.message(
      'Connecte-toi au serveur pour créer ta liste de courses.',
      name: 'shopping_no_list_offline',
      desc: '',
      args: [],
    );
  }

  /// `Ajouter un article (ex : 2 kg de pommes)`
  String get shopping_add_item_hint {
    return Intl.message(
      'Ajouter un article (ex : 2 kg de pommes)',
      name: 'shopping_add_item_hint',
      desc: '',
      args: [],
    );
  }

  /// `La liste est vide.`
  String get shopping_empty {
    return Intl.message(
      'La liste est vide.',
      name: 'shopping_empty',
      desc: '',
      args: [],
    );
  }

  /// `Dans le panier`
  String get shopping_in_cart {
    return Intl.message(
      'Dans le panier',
      name: 'shopping_in_cart',
      desc: '',
      args: [],
    );
  }

  /// `Grouper par rayon`
  String get shopping_group_by_aisle {
    return Intl.message(
      'Grouper par rayon',
      name: 'shopping_group_by_aisle',
      desc: '',
      args: [],
    );
  }

  /// `Trier de A à Z`
  String get shopping_sort_alpha {
    return Intl.message(
      'Trier de A à Z',
      name: 'shopping_sort_alpha',
      desc: '',
      args: [],
    );
  }

  /// `Retirer les articles cochés`
  String get shopping_remove_checked {
    return Intl.message(
      'Retirer les articles cochés',
      name: 'shopping_remove_checked',
      desc: '',
      args: [],
    );
  }

  /// `Vider la liste`
  String get shopping_clear {
    return Intl.message(
      'Vider la liste',
      name: 'shopping_clear',
      desc: '',
      args: [],
    );
  }

  /// `Retirer tous les articles de la liste ?`
  String get shopping_clear_confirm {
    return Intl.message(
      'Retirer tous les articles de la liste ?',
      name: 'shopping_clear_confirm',
      desc: '',
      args: [],
    );
  }

  /// `Exporter en CSV`
  String get shopping_export_csv {
    return Intl.message(
      'Exporter en CSV',
      name: 'shopping_export_csv',
      desc: '',
      args: [],
    );
  }

  /// `Gérer les rayons`
  String get shopping_manage_aisles {
    return Intl.message(
      'Gérer les rayons',
      name: 'shopping_manage_aisles',
      desc: '',
      args: [],
    );
  }

  /// `Article supprimé`
  String get shopping_item_deleted {
    return Intl.message(
      'Article supprimé',
      name: 'shopping_item_deleted',
      desc: '',
      args: [],
    );
  }

  /// `Annuler`
  String get shopping_undo {
    return Intl.message(
      'Annuler',
      name: 'shopping_undo',
      desc: '',
      args: [],
    );
  }

  /// `Modifier l'article`
  String get shopping_edit_item {
    return Intl.message(
      'Modifier l\'article',
      name: 'shopping_edit_item',
      desc: '',
      args: [],
    );
  }

  /// `Article`
  String get shopping_item_name {
    return Intl.message(
      'Article',
      name: 'shopping_item_name',
      desc: '',
      args: [],
    );
  }

  /// `Rayon`
  String get shopping_aisle {
    return Intl.message(
      'Rayon',
      name: 'shopping_aisle',
      desc: '',
      args: [],
    );
  }

  /// `Enregistrer`
  String get common_save {
    return Intl.message(
      'Enregistrer',
      name: 'common_save',
      desc: '',
      args: [],
    );
  }

  /// `Ajouter à la liste de courses`
  String get shopping_add_to_list {
    return Intl.message(
      'Ajouter à la liste de courses',
      name: 'shopping_add_to_list',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =0{Aucun ingrédient} =1{Ajouter 1 ingrédient} other{Ajouter {count} ingrédients}}`
  String shopping_add_to_list_button(num count) {
    return Intl.plural(
      count,
      zero: 'Aucun ingrédient',
      one: 'Ajouter 1 ingrédient',
      other: 'Ajouter $count ingrédients',
      name: 'shopping_add_to_list_button',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 article ajouté à {list}} other{{count} articles ajoutés à {list}}}`
  String shopping_added(num count, Object list) {
    return Intl.plural(
      count,
      one: '1 article ajouté à $list',
      other: '$count articles ajoutés à $list',
      name: 'shopping_added',
      desc: '',
      args: [count, list],
    );
  }

  /// `Pour`
  String get shopping_servings {
    return Intl.message(
      'Pour',
      name: 'shopping_servings',
      desc: '',
      args: [],
    );
  }

  /// `Unités différentes`
  String get shopping_unit_conflict_title {
    return Intl.message(
      'Unités différentes',
      name: 'shopping_unit_conflict_title',
      desc: '',
      args: [],
    );
  }

  /// `Ces ingrédients sont déjà dans la liste avec une autre unité. Choisis s'il faut les convertir et les additionner, ou les garder sur une ligne séparée.`
  String get shopping_unit_conflict_description {
    return Intl.message(
      'Ces ingrédients sont déjà dans la liste avec une autre unité. Choisis s\'il faut les convertir et les additionner, ou les garder sur une ligne séparée.',
      name: 'shopping_unit_conflict_description',
      desc: '',
      args: [],
    );
  }

  /// `Déjà dans la liste : {quantity}`
  String shopping_unit_conflict_existing(Object quantity) {
    return Intl.message(
      'Déjà dans la liste : $quantity',
      name: 'shopping_unit_conflict_existing',
      desc: '',
      args: [quantity],
    );
  }

  /// `Additionner ({total})`
  String shopping_unit_conflict_merge(Object total) {
    return Intl.message(
      'Additionner ($total)',
      name: 'shopping_unit_conflict_merge',
      desc: '',
      args: [total],
    );
  }

  /// `Ligne séparée`
  String get shopping_unit_conflict_separate {
    return Intl.message(
      'Ligne séparée',
      name: 'shopping_unit_conflict_separate',
      desc: '',
      args: [],
    );
  }

  /// `Rayons`
  String get shopping_aisles_title {
    return Intl.message(
      'Rayons',
      name: 'shopping_aisles_title',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau rayon`
  String get shopping_add_aisle {
    return Intl.message(
      'Nouveau rayon',
      name: 'shopping_add_aisle',
      desc: '',
      args: [],
    );
  }

  /// `Nom du rayon`
  String get shopping_aisle_name {
    return Intl.message(
      'Nom du rayon',
      name: 'shopping_aisle_name',
      desc: '',
      args: [],
    );
  }

  /// `Revenir aux rayons par défaut`
  String get shopping_reset_aisles {
    return Intl.message(
      'Revenir aux rayons par défaut',
      name: 'shopping_reset_aisles',
      desc: '',
      args: [],
    );
  }

  /// `Remplacer tes rayons par ceux par défaut ? Les rayons déjà choisis pour tes ingrédients sont conservés.`
  String get shopping_reset_aisles_confirm {
    return Intl.message(
      'Remplacer tes rayons par ceux par défaut ? Les rayons déjà choisis pour tes ingrédients sont conservés.',
      name: 'shopping_reset_aisles_confirm',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer le rayon « {name} » ? Les articles déjà dans tes listes gardent leur rayon.`
  String shopping_delete_aisle_confirm(Object name) {
    return Intl.message(
      'Supprimer le rayon « $name » ? Les articles déjà dans tes listes gardent leur rayon.',
      name: 'shopping_delete_aisle_confirm',
      desc: '',
      args: [name],
    );
  }

  /// `Liste exportée`
  String get shopping_csv_exported {
    return Intl.message(
      'Liste exportée',
      name: 'shopping_csv_exported',
      desc: '',
      args: [],
    );
  }

  /// `Pour : {recipes}`
  String shopping_from_recipes(Object recipes) {
    return Intl.message(
      'Pour : $recipes',
      name: 'shopping_from_recipes',
      desc: '',
      args: [recipes],
    );
  }

  /// `Rayon;Article;Quantité;Unité;Coché;Recettes`
  String get shopping_csv_header {
    return Intl.message(
      'Rayon;Article;Quantité;Unité;Coché;Recettes',
      name: 'shopping_csv_header',
      desc: '',
      args: [],
    );
  }

  /// `Aucune liste disponible. Ouvre les listes de courses une fois connecté pour créer la tienne.`
  String get shopping_no_writable_list {
    return Intl.message(
      'Aucune liste disponible. Ouvre les listes de courses une fois connecté pour créer la tienne.',
      name: 'shopping_no_writable_list',
      desc: '',
      args: [],
    );
  }

  /// `Partager la liste`
  String get shopping_share {
    return Intl.message(
      'Partager la liste',
      name: 'shopping_share',
      desc: '',
      args: [],
    );
  }

  /// `Partager le lien`
  String get common_share_link {
    return Intl.message(
      'Partager le lien',
      name: 'common_share_link',
      desc: '',
      args: [],
    );
  }

  /// `Les personnes qui ouvrent ce lien rejoignent la liste et peuvent la modifier.`
  String get shopping_share_description {
    return Intl.message(
      'Les personnes qui ouvrent ce lien rejoignent la liste et peuvent la modifier.',
      name: 'shopping_share_description',
      desc: '',
      args: [],
    );
  }

  /// `Membres`
  String get common_members {
    return Intl.message(
      'Membres',
      name: 'common_members',
      desc: '',
      args: [],
    );
  }

  /// `propriétaire`
  String get common_owner {
    return Intl.message(
      'propriétaire',
      name: 'common_owner',
      desc: '',
      args: [],
    );
  }

  /// `toi`
  String get common_you {
    return Intl.message(
      'toi',
      name: 'common_you',
      desc: '',
      args: [],
    );
  }

  /// `Retirer {name} de la liste ?`
  String common_remove_member(Object name) {
    return Intl.message(
      'Retirer $name de la liste ?',
      name: 'common_remove_member',
      desc: '',
      args: [name],
    );
  }

  /// `Quitter la liste`
  String get shopping_leave {
    return Intl.message(
      'Quitter la liste',
      name: 'shopping_leave',
      desc: '',
      args: [],
    );
  }

  /// `Quitter « {name} » ? Tu n'y auras plus accès.`
  String shopping_leave_confirm(Object name) {
    return Intl.message(
      'Quitter « $name » ? Tu n\'y auras plus accès.',
      name: 'shopping_leave_confirm',
      desc: '',
      args: [name],
    );
  }

  /// `Rejoindre une liste`
  String get shopping_join {
    return Intl.message(
      'Rejoindre une liste',
      name: 'shopping_join',
      desc: '',
      args: [],
    );
  }

  /// `Lien ou code de la liste`
  String get shopping_join_hint {
    return Intl.message(
      'Lien ou code de la liste',
      name: 'shopping_join_hint',
      desc: '',
      args: [],
    );
  }

  /// `Rejoindre cette liste de courses ? Tu pourras la consulter et la modifier.`
  String get shopping_join_confirm {
    return Intl.message(
      'Rejoindre cette liste de courses ? Tu pourras la consulter et la modifier.',
      name: 'shopping_join_confirm',
      desc: '',
      args: [],
    );
  }

  /// `Impossible de rejoindre la liste. Vérifie le lien et ta connexion.`
  String get shopping_join_failed {
    return Intl.message(
      'Impossible de rejoindre la liste. Vérifie le lien et ta connexion.',
      name: 'shopping_join_failed',
      desc: '',
      args: [],
    );
  }

  /// `Tu as rejoint « {name} »`
  String shopping_joined(Object name) {
    return Intl.message(
      'Tu as rejoint « $name »',
      name: 'shopping_joined',
      desc: '',
      args: [name],
    );
  }

  /// `Menus`
  String get menu_title {
    return Intl.message(
      'Menus',
      name: 'menu_title',
      desc: '',
      args: [],
    );
  }

  /// `Nouveau menu`
  String get menu_new {
    return Intl.message(
      'Nouveau menu',
      name: 'menu_new',
      desc: '',
      args: [],
    );
  }

  /// `Nom du menu`
  String get menu_name {
    return Intl.message(
      'Nom du menu',
      name: 'menu_name',
      desc: '',
      args: [],
    );
  }

  /// `Semaine du {date}`
  String menu_default_name(Object date) {
    return Intl.message(
      'Semaine du $date',
      name: 'menu_default_name',
      desc: '',
      args: [date],
    );
  }

  /// `Mes menus`
  String get menu_my_menus {
    return Intl.message(
      'Mes menus',
      name: 'menu_my_menus',
      desc: '',
      args: [],
    );
  }

  /// `Aucun menu pour l'instant.`
  String get menu_none {
    return Intl.message(
      'Aucun menu pour l\'instant.',
      name: 'menu_none',
      desc: '',
      args: [],
    );
  }

  /// `Période`
  String get menu_period {
    return Intl.message(
      'Période',
      name: 'menu_period',
      desc: '',
      args: [],
    );
  }

  /// `Modifier le menu`
  String get menu_edit {
    return Intl.message(
      'Modifier le menu',
      name: 'menu_edit',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer le menu`
  String get menu_delete {
    return Intl.message(
      'Supprimer le menu',
      name: 'menu_delete',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer « {name} » et tous ses repas ?`
  String menu_delete_confirm(Object name) {
    return Intl.message(
      'Supprimer « $name » et tous ses repas ?',
      name: 'menu_delete_confirm',
      desc: '',
      args: [name],
    );
  }

  /// `Les repas en dehors de la nouvelle période seront supprimés.`
  String get menu_period_shrink_confirm {
    return Intl.message(
      'Les repas en dehors de la nouvelle période seront supprimés.',
      name: 'menu_period_shrink_confirm',
      desc: '',
      args: [],
    );
  }

  /// `Ajouter un repas`
  String get menu_add_meal {
    return Intl.message(
      'Ajouter un repas',
      name: 'menu_add_meal',
      desc: '',
      args: [],
    );
  }

  /// `Modifier le repas`
  String get menu_edit_meal {
    return Intl.message(
      'Modifier le repas',
      name: 'menu_edit_meal',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer le repas`
  String get menu_delete_meal {
    return Intl.message(
      'Supprimer le repas',
      name: 'menu_delete_meal',
      desc: '',
      args: [],
    );
  }

  /// `Petit-déjeuner`
  String get menu_meal_breakfast {
    return Intl.message(
      'Petit-déjeuner',
      name: 'menu_meal_breakfast',
      desc: '',
      args: [],
    );
  }

  /// `Déjeuner`
  String get menu_meal_lunch {
    return Intl.message(
      'Déjeuner',
      name: 'menu_meal_lunch',
      desc: '',
      args: [],
    );
  }

  /// `Goûter`
  String get menu_meal_snack {
    return Intl.message(
      'Goûter',
      name: 'menu_meal_snack',
      desc: '',
      args: [],
    );
  }

  /// `Dîner`
  String get menu_meal_dinner {
    return Intl.message(
      'Dîner',
      name: 'menu_meal_dinner',
      desc: '',
      args: [],
    );
  }

  /// `Autre`
  String get menu_meal_other {
    return Intl.message(
      'Autre',
      name: 'menu_meal_other',
      desc: '',
      args: [],
    );
  }

  /// `Nom du repas`
  String get menu_meal_custom_label {
    return Intl.message(
      'Nom du repas',
      name: 'menu_meal_custom_label',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 convive} other{{count} convives}}`
  String menu_guests(num count) {
    return Intl.plural(
      count,
      one: '1 convive',
      other: '$count convives',
      name: 'menu_guests',
      desc: '',
      args: [count],
    );
  }

  /// `Convives`
  String get menu_guests_label {
    return Intl.message(
      'Convives',
      name: 'menu_guests_label',
      desc: '',
      args: [],
    );
  }

  /// `Ajouter un plat`
  String get menu_add_dish {
    return Intl.message(
      'Ajouter un plat',
      name: 'menu_add_dish',
      desc: '',
      args: [],
    );
  }

  /// `Retirer le plat`
  String get menu_remove_dish {
    return Intl.message(
      'Retirer le plat',
      name: 'menu_remove_dish',
      desc: '',
      args: [],
    );
  }

  /// `Cette recette ne se compte pas en personnes : choisis la quantité à préparer pour ce repas.`
  String get menu_dish_quantity_help {
    return Intl.message(
      'Cette recette ne se compte pas en personnes : choisis la quantité à préparer pour ce repas.',
      name: 'menu_dish_quantity_help',
      desc: '',
      args: [],
    );
  }

  /// `Choisir un vin`
  String get menu_wine_choose {
    return Intl.message(
      'Choisir un vin',
      name: 'menu_wine_choose',
      desc: '',
      args: [],
    );
  }

  /// `Changer le vin`
  String get menu_wine_change {
    return Intl.message(
      'Changer le vin',
      name: 'menu_wine_change',
      desc: '',
      args: [],
    );
  }

  /// `Retirer le vin`
  String get menu_wine_remove {
    return Intl.message(
      'Retirer le vin',
      name: 'menu_wine_remove',
      desc: '',
      args: [],
    );
  }

  /// `Vin pour « {dish} »`
  String menu_wine_for(Object dish) {
    return Intl.message(
      'Vin pour « $dish »',
      name: 'menu_wine_for',
      desc: '',
      args: [dish],
    );
  }

  /// `Toute ma cave`
  String get menu_wine_whole_cellar {
    return Intl.message(
      'Toute ma cave',
      name: 'menu_wine_whole_cellar',
      desc: '',
      args: [],
    );
  }

  /// `Choisir une recette`
  String get menu_pick_recipe {
    return Intl.message(
      'Choisir une recette',
      name: 'menu_pick_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Entrée`
  String get menu_course_starter {
    return Intl.message(
      'Entrée',
      name: 'menu_course_starter',
      desc: '',
      args: [],
    );
  }

  /// `Plat`
  String get menu_course_main {
    return Intl.message(
      'Plat',
      name: 'menu_course_main',
      desc: '',
      args: [],
    );
  }

  /// `Dessert`
  String get menu_course_dessert {
    return Intl.message(
      'Dessert',
      name: 'menu_course_dessert',
      desc: '',
      args: [],
    );
  }

  /// `Autre`
  String get menu_course_other {
    return Intl.message(
      'Autre',
      name: 'menu_course_other',
      desc: '',
      args: [],
    );
  }

  /// `Type de plat`
  String get menu_course_custom {
    return Intl.message(
      'Type de plat',
      name: 'menu_course_custom',
      desc: '',
      args: [],
    );
  }

  /// `Le type de plat est aussi enregistré sur la recette.`
  String get menu_course_saved_on_recipe {
    return Intl.message(
      'Le type de plat est aussi enregistré sur la recette.',
      name: 'menu_course_saved_on_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Tu ne peux pas modifier le livre de cette recette : le type de plat reste dans le menu.`
  String get menu_course_menu_only {
    return Intl.message(
      'Tu ne peux pas modifier le livre de cette recette : le type de plat reste dans le menu.',
      name: 'menu_course_menu_only',
      desc: '',
      args: [],
    );
  }

  /// `Exporter en PDF`
  String get menu_export_pdf {
    return Intl.message(
      'Exporter en PDF',
      name: 'menu_export_pdf',
      desc: '',
      args: [],
    );
  }

  /// `Menu exporté`
  String get menu_pdf_exported {
    return Intl.message(
      'Menu exporté',
      name: 'menu_pdf_exported',
      desc: '',
      args: [],
    );
  }

  /// `Vider la liste avant ?`
  String get menu_clear_list_first_title {
    return Intl.message(
      'Vider la liste avant ?',
      name: 'menu_clear_list_first_title',
      desc: '',
      args: [],
    );
  }

  /// `« {list} » contient déjà des articles. Les retirer avant d'ajouter les ingrédients du menu ?`
  String menu_clear_list_first_description(Object list) {
    return Intl.message(
      '« $list » contient déjà des articles. Les retirer avant d\'ajouter les ingrédients du menu ?',
      name: 'menu_clear_list_first_description',
      desc: '',
      args: [list],
    );
  }

  /// `Garder`
  String get menu_keep {
    return Intl.message(
      'Garder',
      name: 'menu_keep',
      desc: '',
      args: [],
    );
  }

  /// `Vider`
  String get menu_clear {
    return Intl.message(
      'Vider',
      name: 'menu_clear',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 recette absente de cet appareil a été ignorée} other{{count} recettes absentes de cet appareil ont été ignorées}}`
  String menu_missing_recipes(num count) {
    return Intl.plural(
      count,
      one: '1 recette absente de cet appareil a été ignorée',
      other: '$count recettes absentes de cet appareil ont été ignorées',
      name: 'menu_missing_recipes',
      desc: '',
      args: [count],
    );
  }

  /// `Partager le menu`
  String get menu_share {
    return Intl.message(
      'Partager le menu',
      name: 'menu_share',
      desc: '',
      args: [],
    );
  }

  /// `Les personnes qui ouvrent ce lien rejoignent le menu et peuvent le modifier.`
  String get menu_share_description {
    return Intl.message(
      'Les personnes qui ouvrent ce lien rejoignent le menu et peuvent le modifier.',
      name: 'menu_share_description',
      desc: '',
      args: [],
    );
  }

  /// `Quitter le menu`
  String get menu_leave {
    return Intl.message(
      'Quitter le menu',
      name: 'menu_leave',
      desc: '',
      args: [],
    );
  }

  /// `Quitter « {name} » ? Tu n'y auras plus accès.`
  String menu_leave_confirm(Object name) {
    return Intl.message(
      'Quitter « $name » ? Tu n\'y auras plus accès.',
      name: 'menu_leave_confirm',
      desc: '',
      args: [name],
    );
  }

  /// `Rejoindre un menu`
  String get menu_join {
    return Intl.message(
      'Rejoindre un menu',
      name: 'menu_join',
      desc: '',
      args: [],
    );
  }

  /// `Lien ou code du menu`
  String get menu_join_hint {
    return Intl.message(
      'Lien ou code du menu',
      name: 'menu_join_hint',
      desc: '',
      args: [],
    );
  }

  /// `Rejoindre ce menu ? Tu pourras le consulter et le modifier.`
  String get menu_join_confirm {
    return Intl.message(
      'Rejoindre ce menu ? Tu pourras le consulter et le modifier.',
      name: 'menu_join_confirm',
      desc: '',
      args: [],
    );
  }

  /// `Impossible de rejoindre le menu. Vérifie le lien et ta connexion.`
  String get menu_join_failed {
    return Intl.message(
      'Impossible de rejoindre le menu. Vérifie le lien et ta connexion.',
      name: 'menu_join_failed',
      desc: '',
      args: [],
    );
  }

  /// `Tu as rejoint « {name} »`
  String menu_joined(Object name) {
    return Intl.message(
      'Tu as rejoint « $name »',
      name: 'menu_joined',
      desc: '',
      args: [name],
    );
  }

  /// `Aucun repas`
  String get menu_empty_day {
    return Intl.message(
      'Aucun repas',
      name: 'menu_empty_day',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =0{Aucun repas} =1{1 repas} other{{count} repas}}`
  String menu_meals_count(num count) {
    return Intl.plural(
      count,
      zero: 'Aucun repas',
      one: '1 repas',
      other: '$count repas',
      name: 'menu_meals_count',
      desc: '',
      args: [count],
    );
  }

  /// `Tous les livres`
  String get menu_all_books {
    return Intl.message(
      'Tous les livres',
      name: 'menu_all_books',
      desc: '',
      args: [],
    );
  }

  /// `Réinitialiser`
  String get common_reset {
    return Intl.message(
      'Réinitialiser',
      name: 'common_reset',
      desc: '',
      args: [],
    );
  }

  /// `Continuer`
  String get common_continue {
    return Intl.message(
      'Continuer',
      name: 'common_continue',
      desc: '',
      args: [],
    );
  }

  /// `Passer hors ligne`
  String get common_go_offline {
    return Intl.message(
      'Passer hors ligne',
      name: 'common_go_offline',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 modification envoyée} other{{count} modifications envoyées}}`
  String sync_pushed(num count) {
    return Intl.plural(
      count,
      one: '1 modification envoyée',
      other: '$count modifications envoyées',
      name: 'sync_pushed',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 modification refusée : accès non autorisé} other{{count} modifications refusées : accès non autorisé}}`
  String sync_failed_not_authorized(num count) {
    return Intl.plural(
      count,
      one: '1 modification refusée : accès non autorisé',
      other: '$count modifications refusées : accès non autorisé',
      name: 'sync_failed_not_authorized',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 modification refusée : élément introuvable} other{{count} modifications refusées : éléments introuvables}}`
  String sync_failed_not_found(num count) {
    return Intl.plural(
      count,
      one: '1 modification refusée : élément introuvable',
      other: '$count modifications refusées : éléments introuvables',
      name: 'sync_failed_not_found',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 modification refusée : conflit} other{{count} modifications refusées : conflit}}`
  String sync_failed_conflict(num count) {
    return Intl.plural(
      count,
      one: '1 modification refusée : conflit',
      other: '$count modifications refusées : conflit',
      name: 'sync_failed_conflict',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 modification non envoyée, nouvel essai plus tard} other{{count} modifications non envoyées, nouvel essai plus tard}}`
  String sync_requeued(num count) {
    return Intl.plural(
      count,
      one: '1 modification non envoyée, nouvel essai plus tard',
      other: '$count modifications non envoyées, nouvel essai plus tard',
      name: 'sync_requeued',
      desc: '',
      args: [count],
    );
  }

  /// `Tu es hors ligne`
  String get you_are_offline {
    return Intl.message(
      'Tu es hors ligne',
      name: 'you_are_offline',
      desc: '',
      args: [],
    );
  }

  /// `Chargement`
  String get loading {
    return Intl.message(
      'Chargement',
      name: 'loading',
      desc: '',
      args: [],
    );
  }

  /// `De nouveau en ligne`
  String get back_online {
    return Intl.message(
      'De nouveau en ligne',
      name: 'back_online',
      desc: '',
      args: [],
    );
  }

  /// `Un compte existe déjà avec cette adresse email.`
  String get registration_email_exists {
    return Intl.message(
      'Un compte existe déjà avec cette adresse email.',
      name: 'registration_email_exists',
      desc: '',
      args: [],
    );
  }

  /// `Le mot de passe ne respecte pas les règles de sécurité.`
  String get registration_password_invalid {
    return Intl.message(
      'Le mot de passe ne respecte pas les règles de sécurité.',
      name: 'registration_password_invalid',
      desc: '',
      args: [],
    );
  }

  /// `L'inscription a échoué, réessaie plus tard.`
  String get registration_failed {
    return Intl.message(
      'L\'inscription a échoué, réessaie plus tard.',
      name: 'registration_failed',
      desc: '',
      args: [],
    );
  }

  /// `Recette verrouillée`
  String get menu_locked_title {
    return Intl.message(
      'Recette verrouillée',
      name: 'menu_locked_title',
      desc: '',
      args: [],
    );
  }

  /// `Ce plat vient d'un livre auquel tu n'as pas accès. Tu peux demander à son propriétaire l'accès en lecture à ce livre : tu verras alors toutes ses recettes, dont celle-ci.`
  String get menu_locked_description {
    return Intl.message(
      'Ce plat vient d\'un livre auquel tu n\'as pas accès. Tu peux demander à son propriétaire l\'accès en lecture à ce livre : tu verras alors toutes ses recettes, dont celle-ci.',
      name: 'menu_locked_description',
      desc: '',
      args: [],
    );
  }

  /// `Demander l'accès au livre`
  String get menu_request_access {
    return Intl.message(
      'Demander l\'accès au livre',
      name: 'menu_request_access',
      desc: '',
      args: [],
    );
  }

  /// `Demande d'accès au livre envoyée à son propriétaire`
  String get menu_access_requested {
    return Intl.message(
      'Demande d\'accès au livre envoyée à son propriétaire',
      name: 'menu_access_requested',
      desc: '',
      args: [],
    );
  }

  /// `Tu as déjà accès à ce livre : synchronise pour voir la recette.`
  String get menu_access_already {
    return Intl.message(
      'Tu as déjà accès à ce livre : synchronise pour voir la recette.',
      name: 'menu_access_already',
      desc: '',
      args: [],
    );
  }

  /// `Demandes d'accès`
  String get book_access_requests {
    return Intl.message(
      'Demandes d\'accès',
      name: 'book_access_requests',
      desc: '',
      args: [],
    );
  }

  /// `Demande l'accès au livre (pour la recette « {recipe} »)`
  String book_access_request_item(Object recipe) {
    return Intl.message(
      'Demande l\'accès au livre (pour la recette « $recipe »)',
      name: 'book_access_request_item',
      desc: '',
      args: [recipe],
    );
  }

  /// `Donner l'accès au livre`
  String get book_access_accept {
    return Intl.message(
      'Donner l\'accès au livre',
      name: 'book_access_accept',
      desc: '',
      args: [],
    );
  }

  /// `Refuser`
  String get book_access_decline {
    return Intl.message(
      'Refuser',
      name: 'book_access_decline',
      desc: '',
      args: [],
    );
  }

  /// `{name} a maintenant accès au livre en lecture`
  String book_access_accepted(Object name) {
    return Intl.message(
      '$name a maintenant accès au livre en lecture',
      name: 'book_access_accepted',
      desc: '',
      args: [name],
    );
  }

  /// `Demande refusée`
  String get book_access_declined {
    return Intl.message(
      'Demande refusée',
      name: 'book_access_declined',
      desc: '',
      args: [],
    );
  }

  /// `Donner à {name} l'accès en lecture à tout le livre « {book} » ? {name} verra ses {count} recettes, pas seulement « {recipe} ».`
  String book_access_accept_confirm(
      Object name, Object book, Object count, Object recipe) {
    return Intl.message(
      'Donner à $name l\'accès en lecture à tout le livre « $book » ? $name verra ses $count recettes, pas seulement « $recipe ».',
      name: 'book_access_accept_confirm',
      desc: '',
      args: [name, book, count, recipe],
    );
  }

  /// `Confidentialité`
  String get privacy_title {
    return Intl.message(
      'Confidentialité',
      name: 'privacy_title',
      desc: '',
      args: [],
    );
  }

  /// `Cuicuisine est une application de livres de recettes hébergée sur un serveur personnel. Cette page explique quelles données sont traitées, pourquoi, et comment exercer tes droits.`
  String get privacy_intro {
    return Intl.message(
      'Cuicuisine est une application de livres de recettes hébergée sur un serveur personnel. Cette page explique quelles données sont traitées, pourquoi, et comment exercer tes droits.',
      name: 'privacy_intro',
      desc: '',
      args: [],
    );
  }

  /// `Responsable du traitement`
  String get privacy_controller_title {
    return Intl.message(
      'Responsable du traitement',
      name: 'privacy_controller_title',
      desc: '',
      args: [],
    );
  }

  /// `Le responsable du traitement est l'administrateur de ce serveur Cuicuisine. Contact : {email}`
  String privacy_controller(Object email) {
    return Intl.message(
      'Le responsable du traitement est l\'administrateur de ce serveur Cuicuisine. Contact : $email',
      name: 'privacy_controller',
      desc: '',
      args: [email],
    );
  }

  /// `(adresse affichée une fois connecté au serveur)`
  String get privacy_contact_unavailable {
    return Intl.message(
      '(adresse affichée une fois connecté au serveur)',
      name: 'privacy_contact_unavailable',
      desc: '',
      args: [],
    );
  }

  /// `Données traitées`
  String get privacy_data_title {
    return Intl.message(
      'Données traitées',
      name: 'privacy_data_title',
      desc: '',
      args: [],
    );
  }

  /// `Compte : nom, adresse email, mot de passe (stocké haché, jamais en clair).\nContenu : livres, recettes, photos, commentaires, tags et ingrédients, favoris, listes de courses, menus, rayons et demandes d'accès.\nCave à vin (si tu l'importes) : copie en lecture seule des vins en stock de ta cave PLOC (nom, millésime, couleur, appellation, apogée, emplacement). Ni producteurs, ni achats, ni dégustations.\nTechnique : journaux du serveur (dont adresse IP et date des requêtes).`
  String get privacy_data {
    return Intl.message(
      'Compte : nom, adresse email, mot de passe (stocké haché, jamais en clair).\nContenu : livres, recettes, photos, commentaires, tags et ingrédients, favoris, listes de courses, menus, rayons et demandes d\'accès.\nCave à vin (si tu l\'importes) : copie en lecture seule des vins en stock de ta cave PLOC (nom, millésime, couleur, appellation, apogée, emplacement). Ni producteurs, ni achats, ni dégustations.\nTechnique : journaux du serveur (dont adresse IP et date des requêtes).',
      name: 'privacy_data',
      desc: '',
      args: [],
    );
  }

  /// `Finalités et base légale`
  String get privacy_purpose_title {
    return Intl.message(
      'Finalités et base légale',
      name: 'privacy_purpose_title',
      desc: '',
      args: [],
    );
  }

  /// `Ces données servent uniquement à faire fonctionner le service : synchroniser tes recettes entre tes appareils, les partager avec les personnes que tu invites, vérifier ton email et récupérer ton mot de passe. Base légale : l'exécution du service que tu demandes en créant un compte (article 6.1.b du RGPD). Aucune publicité, aucun traceur, aucune revente.`
  String get privacy_purpose {
    return Intl.message(
      'Ces données servent uniquement à faire fonctionner le service : synchroniser tes recettes entre tes appareils, les partager avec les personnes que tu invites, vérifier ton email et récupérer ton mot de passe. Base légale : l\'exécution du service que tu demandes en créant un compte (article 6.1.b du RGPD). Aucune publicité, aucun traceur, aucune revente.',
      name: 'privacy_purpose',
      desc: '',
      args: [],
    );
  }

  /// `Destinataires`
  String get privacy_recipients_title {
    return Intl.message(
      'Destinataires',
      name: 'privacy_recipients_title',
      desc: '',
      args: [],
    );
  }

  /// `Les personnes avec qui tu partages un livre, une liste ou un menu voient ce contenu. Les emails (code de vérification, mot de passe oublié) sont envoyés via Gmail (Google), qui agit comme sous-traitant et peut les traiter aux États-Unis, dans le cadre du Data Privacy Framework UE–États-Unis. Le serveur et ses sauvegardes sont hébergés en France.`
  String get privacy_recipients {
    return Intl.message(
      'Les personnes avec qui tu partages un livre, une liste ou un menu voient ce contenu. Les emails (code de vérification, mot de passe oublié) sont envoyés via Gmail (Google), qui agit comme sous-traitant et peut les traiter aux États-Unis, dans le cadre du Data Privacy Framework UE–États-Unis. Le serveur et ses sauvegardes sont hébergés en France.',
      name: 'privacy_recipients',
      desc: '',
      args: [],
    );
  }

  /// `Durées de conservation`
  String get privacy_retention_title {
    return Intl.message(
      'Durées de conservation',
      name: 'privacy_retention_title',
      desc: '',
      args: [],
    );
  }

  /// `Compte et contenu : jusqu'à la suppression de ton compte.\nJournaux du serveur : 30 jours.\nCodes de vérification et de récupération : 15 minutes, effacés au plus tard après une heure.\nSauvegardes : les 15 dernières, les plus anciennes sont effacées.\nSession : déconnexion après 90 jours sans utilisation, et sur tes autres appareils quand tu changes ton mot de passe.`
  String get privacy_retention {
    return Intl.message(
      'Compte et contenu : jusqu\'à la suppression de ton compte.\nJournaux du serveur : 30 jours.\nCodes de vérification et de récupération : 15 minutes, effacés au plus tard après une heure.\nSauvegardes : les 15 dernières, les plus anciennes sont effacées.\nSession : déconnexion après 90 jours sans utilisation, et sur tes autres appareils quand tu changes ton mot de passe.',
      name: 'privacy_retention',
      desc: '',
      args: [],
    );
  }

  /// `Tes droits`
  String get privacy_rights_title {
    return Intl.message(
      'Tes droits',
      name: 'privacy_rights_title',
      desc: '',
      args: [],
    );
  }

  /// `Tu peux à tout moment :\n• consulter et télécharger tes données (Compte → Télécharger mes données) ;\n• corriger ton nom (Compte) ;\n• supprimer ton compte et tes données (Compte → Supprimer mon compte). Les livres, listes et menus partagés que tu possèdes sont transmis à un autre membre ; ceux que personne d'autre n'utilise sont supprimés. Tes commentaires sont anonymisés.\nPour toute autre demande (rectification de l'email, opposition, limitation, question), écris au contact ci-dessus. Tu peux aussi adresser une réclamation à la CNIL (www.cnil.fr).`
  String get privacy_rights {
    return Intl.message(
      'Tu peux à tout moment :\n• consulter et télécharger tes données (Compte → Télécharger mes données) ;\n• corriger ton nom (Compte) ;\n• supprimer ton compte et tes données (Compte → Supprimer mon compte). Les livres, listes et menus partagés que tu possèdes sont transmis à un autre membre ; ceux que personne d\'autre n\'utilise sont supprimés. Tes commentaires sont anonymisés.\nPour toute autre demande (rectification de l\'email, opposition, limitation, question), écris au contact ci-dessus. Tu peux aussi adresser une réclamation à la CNIL (www.cnil.fr).',
      name: 'privacy_rights',
      desc: '',
      args: [],
    );
  }

  /// `Sécurité`
  String get privacy_security_title {
    return Intl.message(
      'Sécurité',
      name: 'privacy_security_title',
      desc: '',
      args: [],
    );
  }

  /// `Connexion chiffrée (HTTPS), email et mot de passe chiffrés en plus lors de la connexion, mots de passe hachés (bcrypt). Sur ton appareil, les données sont effacées à la déconnexion.`
  String get privacy_security {
    return Intl.message(
      'Connexion chiffrée (HTTPS), email et mot de passe chiffrés en plus lors de la connexion, mots de passe hachés (bcrypt). Sur ton appareil, les données sont effacées à la déconnexion.',
      name: 'privacy_security',
      desc: '',
      args: [],
    );
  }

  /// `Dernière mise à jour : 1er décembre 2026`
  String get privacy_updated {
    return Intl.message(
      'Dernière mise à jour : 1er décembre 2026',
      name: 'privacy_updated',
      desc: '',
      args: [],
    );
  }

  /// `En créant un compte, tu acceptes que tes données soient traitées comme décrit dans la politique de confidentialité.`
  String get privacy_registration_notice {
    return Intl.message(
      'En créant un compte, tu acceptes que tes données soient traitées comme décrit dans la politique de confidentialité.',
      name: 'privacy_registration_notice',
      desc: '',
      args: [],
    );
  }

  /// `Lire la politique de confidentialité`
  String get privacy_read_policy {
    return Intl.message(
      'Lire la politique de confidentialité',
      name: 'privacy_read_policy',
      desc: '',
      args: [],
    );
  }

  /// `Télécharger mes données`
  String get account_export {
    return Intl.message(
      'Télécharger mes données',
      name: 'account_export',
      desc: '',
      args: [],
    );
  }

  /// `Préparation de l'archive avec toutes les photos, ça peut prendre une minute…`
  String get account_export_in_progress {
    return Intl.message(
      'Préparation de l\'archive avec toutes les photos, ça peut prendre une minute…',
      name: 'account_export_in_progress',
      desc: '',
      args: [],
    );
  }

  /// `Données exportées`
  String get account_export_done {
    return Intl.message(
      'Données exportées',
      name: 'account_export_done',
      desc: '',
      args: [],
    );
  }

  /// `L'export a échoué, réessaie une fois connecté.`
  String get account_export_failed {
    return Intl.message(
      'L\'export a échoué, réessaie une fois connecté.',
      name: 'account_export_failed',
      desc: '',
      args: [],
    );
  }

  /// `Vérifie ton email`
  String get registration_code_title {
    return Intl.message(
      'Vérifie ton email',
      name: 'registration_code_title',
      desc: '',
      args: [],
    );
  }

  /// `Code reçu par email`
  String get registration_code_label {
    return Intl.message(
      'Code reçu par email',
      name: 'registration_code_label',
      desc: '',
      args: [],
    );
  }

  /// `Valider`
  String get registration_code_button {
    return Intl.message(
      'Valider',
      name: 'registration_code_button',
      desc: '',
      args: [],
    );
  }

  /// `Un code de vérification a été envoyé à {email}`
  String registration_code_sent(Object email) {
    return Intl.message(
      'Un code de vérification a été envoyé à $email',
      name: 'registration_code_sent',
      desc: '',
      args: [email],
    );
  }

  /// `Trop de codes demandés : attends une minute avant de réessayer.`
  String get registration_code_too_many {
    return Intl.message(
      'Trop de codes demandés : attends une minute avant de réessayer.',
      name: 'registration_code_too_many',
      desc: '',
      args: [],
    );
  }

  /// `Code invalide ou expiré.`
  String get registration_code_invalid {
    return Intl.message(
      'Code invalide ou expiré.',
      name: 'registration_code_invalid',
      desc: '',
      args: [],
    );
  }

  /// `Recettes`
  String get nav_recipes {
    return Intl.message(
      'Recettes',
      name: 'nav_recipes',
      desc: '',
      args: [],
    );
  }

  /// `Découvrir`
  String get nav_discover {
    return Intl.message(
      'Découvrir',
      name: 'nav_discover',
      desc: '',
      args: [],
    );
  }

  /// `Menus`
  String get nav_menus {
    return Intl.message(
      'Menus',
      name: 'nav_menus',
      desc: '',
      args: [],
    );
  }

  /// `Courses`
  String get nav_shopping {
    return Intl.message(
      'Courses',
      name: 'nav_shopping',
      desc: '',
      args: [],
    );
  }

  /// `Au hasard`
  String get discover_random {
    return Intl.message(
      'Au hasard',
      name: 'discover_random',
      desc: '',
      args: [],
    );
  }

  /// `Une autre`
  String get discover_random_another {
    return Intl.message(
      'Une autre',
      name: 'discover_random_another',
      desc: '',
      args: [],
    );
  }

  /// `De saison uniquement`
  String get discover_random_seasonal_only {
    return Intl.message(
      'De saison uniquement',
      name: 'discover_random_seasonal_only',
      desc: '',
      args: [],
    );
  }

  /// `Aucune recette dans tes livres.`
  String get discover_no_recipe {
    return Intl.message(
      'Aucune recette dans tes livres.',
      name: 'discover_no_recipe',
      desc: '',
      args: [],
    );
  }

  /// `Aucune recette de saison dans tes livres ce mois-ci.`
  String get discover_no_seasonal_recipe {
    return Intl.message(
      'Aucune recette de saison dans tes livres ce mois-ci.',
      name: 'discover_no_seasonal_recipe',
      desc: '',
      args: [],
    );
  }

  /// `De saison en {month}`
  String discover_in_season(Object month) {
    return Intl.message(
      'De saison en $month',
      name: 'discover_in_season',
      desc: '',
      args: [month],
    );
  }

  /// `Recettes de saison`
  String get discover_seasonal_recipes {
    return Intl.message(
      'Recettes de saison',
      name: 'discover_seasonal_recipes',
      desc: '',
      args: [],
    );
  }

  /// `Avec : {produces}`
  String discover_seasonal_with(Object produces) {
    return Intl.message(
      'Avec : $produces',
      name: 'discover_seasonal_with',
      desc: '',
      args: [produces],
    );
  }

  /// `Calendrier des fruits et légumes`
  String get calendar_title {
    return Intl.message(
      'Calendrier des fruits et légumes',
      name: 'calendar_title',
      desc: '',
      args: [],
    );
  }

  /// `Voir le calendrier`
  String get calendar_open {
    return Intl.message(
      'Voir le calendrier',
      name: 'calendar_open',
      desc: '',
      args: [],
    );
  }

  /// `Fruits`
  String get calendar_fruits {
    return Intl.message(
      'Fruits',
      name: 'calendar_fruits',
      desc: '',
      args: [],
    );
  }

  /// `Légumes`
  String get calendar_vegetables {
    return Intl.message(
      'Légumes',
      name: 'calendar_vegetables',
      desc: '',
      args: [],
    );
  }

  /// `Chercher un fruit ou un légume`
  String get calendar_search {
    return Intl.message(
      'Chercher un fruit ou un légume',
      name: 'calendar_search',
      desc: '',
      args: [],
    );
  }

  /// `Toute l'année`
  String get calendar_all_year {
    return Intl.message(
      'Toute l\'année',
      name: 'calendar_all_year',
      desc: '',
      args: [],
    );
  }

  /// `Aucun fruit ni légume trouvé.`
  String get calendar_no_result {
    return Intl.message(
      'Aucun fruit ni légume trouvé.',
      name: 'calendar_no_result',
      desc: '',
      args: [],
    );
  }

  /// `Saisons indicatives pour la France métropolitaine.`
  String get calendar_source {
    return Intl.message(
      'Saisons indicatives pour la France métropolitaine.',
      name: 'calendar_source',
      desc: '',
      args: [],
    );
  }

  /// `Ce livre`
  String get search_this_book {
    return Intl.message(
      'Ce livre',
      name: 'search_this_book',
      desc: '',
      args: [],
    );
  }

  /// `Tous les livres`
  String get search_all_books {
    return Intl.message(
      'Tous les livres',
      name: 'search_all_books',
      desc: '',
      args: [],
    );
  }

  /// `En ligne`
  String get profile_online {
    return Intl.message(
      'En ligne',
      name: 'profile_online',
      desc: '',
      args: [],
    );
  }

  /// `Hors ligne`
  String get profile_offline {
    return Intl.message(
      'Hors ligne',
      name: 'profile_offline',
      desc: '',
      args: [],
    );
  }

  /// `Mes livres`
  String get drawer_my_books {
    return Intl.message(
      'Mes livres',
      name: 'drawer_my_books',
      desc: '',
      args: [],
    );
  }

  /// `Ma cave à vin`
  String get cellar_title {
    return Intl.message(
      'Ma cave à vin',
      name: 'cellar_title',
      desc: '',
      args: [],
    );
  }

  /// `Copie de ta cave PLOC, en lecture seule : PLOC reste la référence. Seuls les vins en stock et leurs emplacements sont importés.`
  String get cellar_description {
    return Intl.message(
      'Copie de ta cave PLOC, en lecture seule : PLOC reste la référence. Seuls les vins en stock et leurs emplacements sont importés.',
      name: 'cellar_description',
      desc: '',
      args: [],
    );
  }

  /// `Exporte ta cave depuis PLOC au format CSV, puis choisis Vins.csv et, pour les emplacements, Caves.csv.`
  String get cellar_how_to {
    return Intl.message(
      'Exporte ta cave depuis PLOC au format CSV, puis choisis Vins.csv et, pour les emplacements, Caves.csv.',
      name: 'cellar_how_to',
      desc: '',
      args: [],
    );
  }

  /// `Importer depuis PLOC`
  String get cellar_import {
    return Intl.message(
      'Importer depuis PLOC',
      name: 'cellar_import',
      desc: '',
      args: [],
    );
  }

  /// `Importée le {date}`
  String cellar_imported_on(Object date) {
    return Intl.message(
      'Importée le $date',
      name: 'cellar_imported_on',
      desc: '',
      args: [date],
    );
  }

  /// `{count, plural, =0{Aucun vin en stock} =1{1 vin en stock} other{{count} vins en stock}}`
  String cellar_wines_count(num count) {
    return Intl.plural(
      count,
      zero: 'Aucun vin en stock',
      one: '1 vin en stock',
      other: '$count vins en stock',
      name: 'cellar_wines_count',
      desc: '',
      args: [count],
    );
  }

  /// `Caves utilisées pour les accords`
  String get cellar_used_for_pairing {
    return Intl.message(
      'Caves utilisées pour les accords',
      name: 'cellar_used_for_pairing',
      desc: '',
      args: [],
    );
  }

  /// `Seuls les vins des caves cochées sont proposés avec les recettes et les menus.`
  String get cellar_used_for_pairing_help {
    return Intl.message(
      'Seuls les vins des caves cochées sont proposés avec les recettes et les menus.',
      name: 'cellar_used_for_pairing_help',
      desc: '',
      args: [],
    );
  }

  /// `Sans emplacement`
  String get cellar_no_location {
    return Intl.message(
      'Sans emplacement',
      name: 'cellar_no_location',
      desc: '',
      args: [],
    );
  }

  /// `Aucune cave importée.`
  String get cellar_empty {
    return Intl.message(
      'Aucune cave importée.',
      name: 'cellar_empty',
      desc: '',
      args: [],
    );
  }

  /// `Remplacer ta cave par les {count} vins en stock de cet export ?`
  String cellar_import_confirm(Object count) {
    return Intl.message(
      'Remplacer ta cave par les $count vins en stock de cet export ?',
      name: 'cellar_import_confirm',
      desc: '',
      args: [count],
    );
  }

  /// `Remplacer`
  String get cellar_import_replace {
    return Intl.message(
      'Remplacer',
      name: 'cellar_import_replace',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 vin importé} other{{count} vins importés}}`
  String cellar_import_done(num count) {
    return Intl.plural(
      count,
      one: '1 vin importé',
      other: '$count vins importés',
      name: 'cellar_import_done',
      desc: '',
      args: [count],
    );
  }

  /// `Choisis le fichier Vins.csv exporté par PLOC.`
  String get cellar_import_no_wines_file {
    return Intl.message(
      'Choisis le fichier Vins.csv exporté par PLOC.',
      name: 'cellar_import_no_wines_file',
      desc: '',
      args: [],
    );
  }

  /// `L'import a échoué, réessaie une fois connecté.`
  String get cellar_import_failed {
    return Intl.message(
      'L\'import a échoué, réessaie une fois connecté.',
      name: 'cellar_import_failed',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer ma cave`
  String get cellar_delete {
    return Intl.message(
      'Supprimer ma cave',
      name: 'cellar_delete',
      desc: '',
      args: [],
    );
  }

  /// `Supprimer la copie de ta cave dans Cuicuisine ? Ta cave PLOC n'est pas touchée.`
  String get cellar_delete_confirm {
    return Intl.message(
      'Supprimer la copie de ta cave dans Cuicuisine ? Ta cave PLOC n\'est pas touchée.',
      name: 'cellar_delete_confirm',
      desc: '',
      args: [],
    );
  }

  /// `Apogée {range}`
  String cellar_apogee(Object range) {
    return Intl.message(
      'Apogée $range',
      name: 'cellar_apogee',
      desc: '',
      args: [range],
    );
  }

  /// `Vins de ta cave`
  String get cellar_suggestions {
    return Intl.message(
      'Vins de ta cave',
      name: 'cellar_suggestions',
      desc: '',
      args: [],
    );
  }

  /// `Proposer des vins avec cette recette`
  String get recipe_wine_switch {
    return Intl.message(
      'Proposer des vins avec cette recette',
      name: 'recipe_wine_switch',
      desc: '',
      args: [],
    );
  }

  /// `Désactive-le pour les recettes qui ne demandent pas de vin (sauce, pâte, salade de fruits…).`
  String get recipe_wine_switch_help {
    return Intl.message(
      'Désactive-le pour les recettes qui ne demandent pas de vin (sauce, pâte, salade de fruits…).',
      name: 'recipe_wine_switch_help',
      desc: '',
      args: [],
    );
  }

  /// `Ne pas proposer de vin pour cette recette`
  String get recipe_no_wine_action {
    return Intl.message(
      'Ne pas proposer de vin pour cette recette',
      name: 'recipe_no_wine_action',
      desc: '',
      args: [],
    );
  }

  /// `Plus de vin proposé pour cette recette. Tu peux le réactiver en mode édition.`
  String get recipe_no_wine_done {
    return Intl.message(
      'Plus de vin proposé pour cette recette. Tu peux le réactiver en mode édition.',
      name: 'recipe_no_wine_done',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'fr'),
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
