import 'dart:convert';

import 'package:diacritic/diacritic.dart';
import 'package:flutter/services.dart';

import 'keyword_matcher.dart';

/// Data of the wine pairing, built by tools/build_wine_pairing_model.py:
/// - for each grape (and wine type), the share of wines going with each food
///   category, from the X-Wines dataset (CC0, de Azambuja et al. 2023);
/// - ingredient names → food category (curated + Open Food Facts taxonomy, ODbL).
class WinePairingModel {
  final List<String> categories;
  /// type → category → share (0-1)
  final Map<String, Map<String, double>> typeShares;
  /// share of all wines going with each category (the average wine)
  final Map<String, double> baseShares;
  /// grape alias → type → (number of wines, category → share)
  final Map<String, Map<String, (int, Map<String, double>)>> grapeShares;
  final KeywordMatcher<String> ingredients;

  WinePairingModel._(this.categories, this.typeShares, this.baseShares, this.grapeShares, this.ingredients);

  static WinePairingModel? instance;

  static const String _modelAsset = 'assets/wine_pairing/model.json';
  static const String _ingredientsAsset = 'assets/wine_pairing/ingredients.json';

  /// Loaded at startup (small files). Without it, no wine is proposed.
  static Future<void> load() async {
    instance ??= fromJson(
      await rootBundle.loadString(_modelAsset),
      await rootBundle.loadString(_ingredientsAsset),
    );
  }

  static Map<String, double> _shares(dynamic data) =>
      (data as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toDouble()));

  static WinePairingModel fromJson(String modelJson, String ingredientsJson) {
    final model = jsonDecode(modelJson) as Map<String, dynamic>;
    final names = (jsonDecode(ingredientsJson) as Map<String, dynamic>)['names'] as Map<String, dynamic>;
    final types = model['types'] as Map<String, dynamic>;
    // average wine = all types weighted by their number of wines
    final Map<String, double> base = {};
    int total = 0;
    types.forEach((_, v) {
      final int n = (v['n'] as num).toInt();
      total += n;
      _shares(v['shares']).forEach((c, s) => base[c] = (base[c] ?? 0) + s * n);
    });
    return WinePairingModel._(
      List<String>.from(model['categories']),
      types.map((t, v) => MapEntry(t, _shares(v['shares']))),
      base.map((c, v) => MapEntry(c, v / total)),
      (model['grapes'] as Map<String, dynamic>).map((alias, types) => MapEntry(
            alias,
            (types as Map<String, dynamic>).map((t, v) => MapEntry(t, ((v['n'] as num).toInt(), _shares(v['shares'])))),
          )),
      KeywordMatcher([for (final e in names.entries) (e.key, e.value as String)]),
    );
  }

  /// Same normalization as the build script for grape names.
  static String normalizeGrape(String s) => removeDiacritics(s.toLowerCase())
      .replaceAll(RegExp(r'\d+\s*%'), ' ')
      .replaceAll(RegExp(r'[^a-z ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static const Set<String> _colorWords = {'noir', 'blanc', 'bianco', 'giallo', 'rosa', 'gris', 'grigio', 'nero', 'tinto', 'blanco', 'rouge'};

  /// Statistics of a grape for a wine type: exact name, then without its color
  /// word ("gamay noir" → "gamay"), then its first word ("savagnin blanc").
  (int, Map<String, double>)? grape(String name, String type) {
    final String n = normalizeGrape(name);
    if (n.isEmpty) return null;
    final words = n.split(' ');
    final candidates = <String>[
      n,
      if (words.length > 1 && _colorWords.contains(words.last) && words.first != 'pinot') words.sublist(0, words.length - 1).join(' '),
      if (words.length > 1 && words.first != 'pinot' && words.first != 'cabernet') words.first,
    ];
    for (final alias in candidates) {
      final entry = grapeShares[alias]?[type];
      if (entry != null) return entry;
    }
    return null;
  }

  String? categoryOf(String ingredientName) => ingredients.match(ingredientName);
}
