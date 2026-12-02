import 'dart:convert';

import '../models/cellar_model.dart';

/// Reads the CSV exports of the PLOC app (Windows-1252, ';' separated).
/// Only Vins.csv (wines) and Caves.csv (locations) are used, and only the wines
/// in stock: producers, purchases and tastings are never imported.
class PlocImport {
  PlocImport._();

  // Windows-1252 0x80-0x9F differ from Latin-1 (œ, €, ’, …)
  static const Map<int, int> _cp1252 = {
    0x80: 0x20AC, 0x82: 0x201A, 0x83: 0x0192, 0x84: 0x201E, 0x85: 0x2026, 0x86: 0x2020, 0x87: 0x2021,
    0x88: 0x02C6, 0x89: 0x2030, 0x8A: 0x0160, 0x8B: 0x2039, 0x8C: 0x0152, 0x8E: 0x017D, 0x91: 0x2018,
    0x92: 0x2019, 0x93: 0x201C, 0x94: 0x201D, 0x95: 0x2022, 0x96: 0x2013, 0x97: 0x2014, 0x98: 0x02DC,
    0x99: 0x2122, 0x9A: 0x0161, 0x9B: 0x203A, 0x9C: 0x0153, 0x9E: 0x017E, 0x9F: 0x0178,
  };

  /// UTF-8 when valid (newer exports), Windows-1252 otherwise.
  static String decode(List<int> bytes) {
    try {
      final String text = utf8.decode(bytes);
      return text.startsWith('﻿') ? text.substring(1) : text;
    } on FormatException {
      return String.fromCharCodes(bytes.map((b) => _cp1252[b] ?? b));
    }
  }

  /// CSV with quoted fields (which may contain ';', '""' and line breaks).
  static List<List<String>> parseCsv(String text, {String separator = ';'}) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    bool quoted = false;
    for (int i = 0; i < text.length; i++) {
      final String c = text[i];
      if (quoted) {
        if (c == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            quoted = false;
          }
        } else {
          field.write(c);
        }
      } else if (c == '"') {
        quoted = true;
      } else if (c == separator) {
        row.add(field.toString());
        field.clear();
      } else if (c == '\n' || c == '\r') {
        if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        row.add(field.toString());
        field.clear();
        if (row.any((f) => f.isNotEmpty)) rows.add(row);
        row = <String>[];
      } else {
        field.write(c);
      }
    }
    row.add(field.toString());
    if (row.any((f) => f.isNotEmpty)) rows.add(row);
    return rows;
  }

  static List<Map<String, String>> _records(String text) {
    final rows = parseCsv(text);
    if (rows.isEmpty) return [];
    final header = rows.first.map((h) => h.trim()).toList();
    return rows.skip(1).map((r) => {
      for (int i = 0; i < header.length; i++) header[i]: i < r.length ? r[i].trim() : '',
    }).toList();
  }

  static bool isWinesFile(String text) => text.contains('Nom du vin') && text.contains('Couleur') && text.contains('IdVin');
  static bool isCellarFile(String text) => text.contains('Ligne') && text.contains('Colonne') && text.contains('IdVin');

  /// "2024/2030" → (2024, 2030), "2025" → (2025, null).
  static (int?, int?) parseApogee(String value) {
    final years = RegExp(r'\d{4}').allMatches(value).map((m) => int.parse(m.group(0)!)).toList();
    if (years.isEmpty) return (null, null);
    return (years.first, years.length > 1 ? years[1] : null);
  }

  /// Wines in stock from Vins.csv, with their locations from Caves.csv (optional).
  static List<CellarWine> buildCellar(String winesCsv, {String? cellarCsv}) {
    final Map<String, List<String>> locations = {};
    if (cellarCsv != null) {
      for (final r in _records(cellarCsv)) {
        final String id = r['IdVin'] ?? '';
        if (id.isEmpty) continue;
        final String place = [r['Nom'] ?? '', '${r['Ligne'] ?? ''}/${r['Colonne'] ?? ''}'].where((s) => s.isNotEmpty).join(' · ');
        (locations[id] ??= []).add(place);
      }
    }
    final wines = <CellarWine>[];
    for (final r in _records(winesCsv)) {
      final int stock = int.tryParse(r['Stock (en cave)'] ?? '') ?? int.tryParse(r['Stock'] ?? '') ?? 0;
      final String id = r['IdVin'] ?? '';
      if (stock <= 0 || id.isEmpty) continue; // only what is in stock
      final (from, to) = parseApogee(r['Apogée'] ?? '');
      wines.add(CellarWine(
        id: id,
        name: r['Nom du vin'] ?? '',
        vintage: r['Millésime'] ?? '',
        color: r['Couleur'] ?? '',
        stock: stock,
        country: r['Pays'] ?? '',
        region: r['Région'] ?? '',
        appellation: r['Appellation'] ?? '',
        grapes: (r['Cépages'] ?? '').split(',').map((g) => g.trim()).where((g) => g.isNotEmpty).toList(),
        apogeeFrom: from,
        apogeeTo: to,
        servingTemperature: r['T° de service'] ?? '',
        locations: locations[id] ?? [],
      ));
    }
    return wines;
  }
}
