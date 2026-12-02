import '../database/database_mgr.dart';
import '../models/data_model.dart';
import '../models/default_aisles.dart';
import 'keyword_matcher.dart';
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

  static final KeywordMatcher<String> _matcher = KeywordMatcher([
    for (final entry in defaultAisleKeywords.entries)
      for (final keyword in entry.value) (keyword, entry.key),
  ]);

  /// Default aisle key of an already normalized ingredient name, or null.
  static String? defaultAisleKeyFor(String normalizedName) => _matcher.matchNormalized(normalizedName);
}
