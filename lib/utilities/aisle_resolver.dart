import '../database/database_mgr.dart';
import '../models/data_model.dart';
import '../models/default_aisles.dart';
import 'recipe_import_parser.dart';

/// Aisle of an ingredient for the current user: their own choice first,
/// then the built-in dictionary, then "Other".
class AisleResolver {
  final String locale;
  final AppUser? user;

  AisleResolver({required this.locale, required this.user});

  factory AisleResolver.current(String locale) =>
      AisleResolver(locale: locale, user: DatabaseMgr().localMgr.getUser());

  /// The user's aisles in store order (defaults until customized).
  List<String> get aisles => user?.aisles ?? defaultAisleNames(locale);

  String get otherAisle {
    final String other = defaultAisleName('other', locale);
    return aisles.contains(other) || aisles.isEmpty ? other : aisles.last;
  }

  String aisleFor(String ingredientName) {
    final String normalized = RecipeImportParser.normalizeName(ingredientName);
    final String? custom = user?.ingredientAisles?[normalized];
    if (custom != null) return custom;
    final String? key = defaultAisleKeyFor(normalized);
    if (key != null) {
      final String name = defaultAisleName(key, locale);
      if (aisles.contains(name)) return name;
    }
    return otherAisle;
  }

  /// Remembers the aisle chosen for an ingredient (synced with the user profile).
  static Future<void> learn(String ingredientName, String aisle) async {
    final AppUser? user = DatabaseMgr().localMgr.getUser();
    if (user == null) return;
    final String normalized = RecipeImportParser.normalizeName(ingredientName);
    if (user.ingredientAisles?[normalized] == aisle) return;
    await DatabaseMgr().localMgr.updateUser(
      ingredientAisles: {...?user.ingredientAisles, normalized: aisle},
    );
  }

  // ── Built-in dictionary ─────────────────────────────────────────────

  static List<(List<String>, String)>? _keywords;

  /// Normalized keywords as word lists, longest first.
  static List<(List<String>, String)> get _sortedKeywords {
    if (_keywords != null) return _keywords!;
    final list = <(List<String>, String)>[];
    defaultAisleKeywords.forEach((key, words) {
      for (final w in words) {
        final normalized = RecipeImportParser.normalizeName(w);
        if (normalized.isNotEmpty) list.add((normalized.split(' '), key));
      }
    });
    list.sort((a, b) {
      final byWords = b.$1.length.compareTo(a.$1.length);
      return byWords != 0 ? byWords : b.$1.join(' ').length.compareTo(a.$1.join(' ').length);
    });
    return _keywords = list;
  }

  /// Default aisle key of an already normalized ingredient name, or null.
  static String? defaultAisleKeyFor(String normalizedName) {
    final List<String> words = normalizedName.split(' ');
    for (final (keyword, key) in _sortedKeywords) {
      for (int i = 0; i + keyword.length <= words.length; i++) {
        bool match = true;
        for (int j = 0; j < keyword.length; j++) {
          if (words[i + j] != keyword[j]) {
            match = false;
            break;
          }
        }
        if (match) return key;
      }
    }
    return null;
  }
}
