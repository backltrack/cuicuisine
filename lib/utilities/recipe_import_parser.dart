import 'dart:convert';

import 'package:diacritic/diacritic.dart';

import '../models/data_model.dart';
import '../models/local_model.dart';

/// Recipe as returned by the backend `/import/recipe` (schema.org Recipe, normalized).
class ImportedRecipe {
  final String name;
  final String recipeYield;
  final String prepTime;
  final String cookTime;
  final String totalTime;
  final List<String> ingredients;
  final List<String> steps;
  final String sourceUrl;

  ImportedRecipe({
    required this.name,
    required this.recipeYield,
    required this.prepTime,
    required this.cookTime,
    required this.totalTime,
    required this.ingredients,
    required this.steps,
    required this.sourceUrl,
  });

  factory ImportedRecipe.fromJson(Map<String, dynamic> data) => ImportedRecipe(
    name: data['name'] as String? ?? '',
    recipeYield: data['recipeYield'] as String? ?? '',
    prepTime: data['prepTime'] as String? ?? '',
    cookTime: data['cookTime'] as String? ?? '',
    totalTime: data['totalTime'] as String? ?? '',
    ingredients: List<String>.from(data['ingredients'] ?? const []),
    steps: List<String>.from(data['steps'] ?? const []),
    sourceUrl: data['sourceUrl'] as String? ?? '',
  );
}

/// One ingredient line split into quantity / unit / name.
class ParsedIngredientLine {
  final String original;
  final double? quantity;

  /// App unit code ('none', 'g', 'cL', 'cas', 'pincée'...), in the given locale.
  final String unit;

  /// Unit word found in the line but not handled by the app ("sachet", "botte"...).
  final String? unsupportedUnit;
  final String name;

  ParsedIngredientLine({
    required this.original,
    required this.quantity,
    required this.unit,
    required this.unsupportedUnit,
    required this.name,
  });
}

class RecipeImportParser {
  final Unit unitMgr;

  RecipeImportParser(this.unitMgr);

  // ── Durations / yield ──────────────────────────────────────────────

  /// ISO 8601 duration ("PT1H5M", "PT0H10M", "P1DT2H") to minutes. 0 if invalid.
  static int isoDurationToMinutes(String iso) {
    final match = RegExp(
      r'^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$',
      caseSensitive: false,
    ).firstMatch(iso.trim());
    if (match == null) return 0;
    int part(int i) => int.tryParse(match.group(i) ?? '') ?? 0;
    return part(1) * 24 * 60 + part(2) * 60 + part(3) + (part(4) >= 30 ? 1 : 0);
  }

  /// "4 personnes" → (4, "personnes"), "6" → (6, ""), "" → (null, "").
  static (int?, String) parseYield(String value) {
    final match = RegExp(r'(\d+)\s*(.*)').firstMatch(value.trim());
    if (match == null) return (null, value.trim());
    return (int.tryParse(match.group(1)!), match.group(2)!.trim());
  }

  // ── Ingredient lines ───────────────────────────────────────────────

  static const Map<String, double> _unicodeFractions = {
    '½': .5, '¼': .25, '¾': .75, '⅓': 1 / 3, '⅔': 2 / 3, '⅛': .125,
  };

  static const String _fractionChars = '½¼¾⅓⅔⅛';

  // "1 1/2", "1/2"
  static final RegExp _fractionRe = RegExp(r'^(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)');
  // "1", "1.5", "1,5", "1½", "½"
  static final RegExp _decimalRe = RegExp('^(\\d+(?:[.,]\\d+)?)?\\s*([$_fractionChars])?');
  // range end, the first value is kept: "2-3", "2 à 3", "2 to 3"
  static final RegExp _rangeEndRe = RegExp(r'^\s*(?:-|à|a|to)\s*\d+(?:[.,]\d+)?(?:\s*/\s*\d+)?');

  /// Leading quantity of [text] and the number of characters it uses.
  static (double?, int) _parseQuantity(String text) {
    double? q;
    int end = 0;
    final f = _fractionRe.firstMatch(text);
    if (f != null) {
      q = (int.tryParse(f.group(1) ?? '') ?? 0) + int.parse(f.group(2)!) / int.parse(f.group(3)!);
      end = f.end;
    } else {
      final d = _decimalRe.firstMatch(text);
      if (d != null && (d.group(1) != null || d.group(2) != null)) {
        q = (double.tryParse((d.group(1) ?? '0').replaceAll(',', '.')) ?? 0) +
            (d.group(2) != null ? _unicodeFractions[d.group(2)!]! : 0);
        end = d.end;
      }
    }
    if (q == null) return (null, 0);
    final r = _rangeEndRe.firstMatch(text.substring(end));
    if (r != null) end += r.end;
    return (q, end);
  }

  /// Unit synonyms (normalized, without accents) → app unit key.
  /// Keys: mass/volume units are codes, others are resolved with the locale below.
  static const Map<String, String> _unitSynonyms = {
    // mass
    'g': 'g', 'gr': 'g', 'gramme': 'g', 'grammes': 'g',
    'kg': 'kg', 'kilo': 'kg', 'kilos': 'kg', 'kilogramme': 'kg', 'kilogrammes': 'kg',
    'lb': 'lb', 'lbs': 'lb', 'oz': 'oz',
    // volume
    'ml': 'mL', 'millilitre': 'mL', 'millilitres': 'mL',
    'cl': 'cL', 'centilitre': 'cL', 'centilitres': 'cL',
    'dl': 'dL', 'decilitre': 'dL', 'decilitres': 'dL',
    'l': 'L', 'litre': 'L', 'litres': 'L',
    'c. a c.': 'tsp', 'c.a.c.': 'tsp', 'c.a.c': 'tsp', 'c a c': 'tsp', 'cac': 'tsp', 'cc': 'tsp',
    'c. a cafe': 'tsp', 'cuillere a cafe': 'tsp', 'cuilleres a cafe': 'tsp',
    'cuilleree a cafe': 'tsp', 'cuillerees a cafe': 'tsp', 'tsp': 'tsp', 'teaspoon': 'tsp', 'teaspoons': 'tsp',
    'c. a s.': 'tbs', 'c.a.s.': 'tbs', 'c.a.s': 'tbs', 'c a s': 'tbs', 'cas': 'tbs', 'cs': 'tbs',
    'c. a soupe': 'tbs', 'cuillere a soupe': 'tbs', 'cuilleres a soupe': 'tbs',
    'cuilleree a soupe': 'tbs', 'cuillerees a soupe': 'tbs', 'tbsp': 'tbs', 'tbs': 'tbs',
    'tablespoon': 'tbs', 'tablespoons': 'tbs',
    'tasse': 'cup', 'tasses': 'cup', 'cup': 'cup', 'cups': 'cup',
    // small quantities
    'pincee': 'pinch', 'pincees': 'pinch', 'pinch': 'pinch',
    'goutte': 'drop', 'gouttes': 'drop', 'drop': 'drop', 'drops': 'drop',
    'verre': 'glass', 'verres': 'glass', 'glass': 'glass',
    'bouchon': 'cap', 'bouchons': 'cap', 'cap': 'cap',
    // count words: no unit
    'unite': 'none', 'unites': 'none', 'piece': 'none', 'pieces': 'none',
  };

  /// Countable containers the app has no unit for: kept as a warning.
  static const Set<String> _unsupportedUnits = {
    'sachet', 'feuille', 'botte', 'morceau', 'grain', 'gousse', 'tranche', 'boite',
    'brin', 'branche', 'tige', 'pot', 'paquet', 'filet', 'poignee', 'bocal', 'barquette',
    'rouleau', 'brique', 'cube', 'zeste', 'noix', 'noisette', 'bouquet', 'tablette',
    'carre', 'boule', 'bloc', 'cuillere', 'cuilleree', 'louche', 'bol',
  };

  static final List<String> _unitKeysLongestFirst = _unitSynonyms.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  static final RegExp _articleRe = RegExp(r"^(?:de\s+|d['’]\s*|des\s+|du\s+|of\s+)", caseSensitive: false);
  static final RegExp _pluralMarkRe = RegExp(r'\((?:s|x|es)\)', caseSensitive: false);

  ParsedIngredientLine parseLine(String line) {
    String rest = line.trim().replaceAll(_pluralMarkRe, '');

    // quantity
    var (double? quantity, int qEnd) = _parseQuantity(rest);
    rest = rest.substring(qEnd).trimLeft();

    // unit (only meaningful after a quantity)
    String unit = 'none';
    String? unsupported;
    if (quantity != null) {
      final String normRest = _stripAccents(rest.toLowerCase());
      for (final key in _unitKeysLongestFirst) {
        if (_startsWithWord(normRest, key)) {
          final String code = _unitSynonyms[key]!;
          rest = rest.substring(key.length);
          if (code == 'dL') {
            unit = 'cL';
            quantity = quantity! * 10;
          } else {
            unit = _localUnit(code);
          }
          break;
        }
      }
      if (unit == 'none') {
        final firstWord = RegExp(r'^([^\s]+)').firstMatch(normRest)?.group(1) ?? '';
        final singular = firstWord.endsWith('s') ? firstWord.substring(0, firstWord.length - 1) : firstWord;
        if (_unsupportedUnits.contains(singular) || _unsupportedUnits.contains(firstWord)) {
          unsupported = rest.trim().split(RegExp(r'\s+')).first;
          rest = rest.trim().substring(unsupported.length);
        }
      }
    }

    String name = rest.trim().replaceFirst(RegExp(r'^\.\s*'), '').replaceFirst(_articleRe, '').trim();
    if (name.isNotEmpty) name = name[0].toLowerCase() + name.substring(1);

    return ParsedIngredientLine(
      original: line,
      quantity: quantity,
      unit: unit,
      unsupportedUnit: unsupported,
      name: name,
    );
  }

  // the unit must be followed by a separator ("g de", "g farine", "cl.") not glued to a word ("gingembre")
  static bool _startsWithWord(String text, String word) {
    if (!text.startsWith(word)) return false;
    if (text.length == word.length) return true;
    final next = text[word.length];
    return word.endsWith('.') || RegExp(r"[\s.'’]").hasMatch(next);
  }

  String _localUnit(String code) {
    switch (code) {
      case 'tsp':
        return unitMgr.volumes.tsp;
      case 'tbs':
        return unitMgr.volumes.tbs;
      case 'cup':
        return unitMgr.volumes.cup;
      case 'pinch':
        return unitMgr.quantities.pinch;
      case 'drop':
        return unitMgr.quantities.drop;
      case 'glass':
        return unitMgr.quantities.glass;
      case 'cap':
        return unitMgr.quantities.cap;
      default:
        return code;
    }
  }

  // ── Matching with book ingredients ─────────────────────────────────

  static String _stripAccents(String s) =>
      removeDiacritics(s.replaceAll('œ', 'oe').replaceAll('Œ', 'Oe').replaceAll('æ', 'ae'));

  /// Comparable form: lowercase, no accents, simple singular, no articles.
  static String normalizeName(String name) {
    final words = _stripAccents(name.toLowerCase())
        .replaceAll(_pluralMarkRe, '')
        .split(RegExp(r"[\s'’-]+"))
        .where((w) => w.isNotEmpty && !const {'de', 'd', 'du', 'des', 'la', 'le', 'les', 'a', 'au', 'aux', 'en'}.contains(w))
        .map((w) => w.length > 3 && (w.endsWith('s') || w.endsWith('x')) ? w.substring(0, w.length - 1) : w);
    return words.join(' ');
  }

  /// Exact match on the normalized name, if any.
  static BookIngredient? exactMatch(String name, List<BookIngredient> candidates) {
    final String n = normalizeName(name);
    for (final bi in candidates) {
      if (normalizeName(bi.name) == n) return bi;
    }
    return null;
  }

  /// Book ingredients sorted by similarity with [name] (best first), only those sharing a word.
  static List<BookIngredient> suggestions(String name, List<BookIngredient> candidates, {int max = 5}) {
    final Set<String> words = normalizeName(name).split(' ').where((w) => w.length > 2).toSet();
    final scored = <(BookIngredient, double)>[];
    for (final bi in candidates) {
      final Set<String> biWords = normalizeName(bi.name).split(' ').where((w) => w.length > 2).toSet();
      final int common = words.intersection(biWords).length;
      if (common == 0) continue;
      // favor candidates whose words are all found (ex: "lardon" for "allumette lardon fume")
      scored.add((bi, common / biWords.length + common / words.length));
    }
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.take(max).map((e) => e.$1).toList();
  }

  // ── Steps ──────────────────────────────────────────────────────────

  /// Plain text to the Quill delta JSON stored in RecipeStep.step.
  static String textToQuillJson(String text) {
    final String body = text.trim().replaceAll('\r\n', '\n');
    return jsonEncode([
      {'insert': '$body\n'},
    ]);
  }
}
