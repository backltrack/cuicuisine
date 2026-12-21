import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/models/cellar_model.dart';
import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/models/update_model.dart';
import 'package:cuicuisine/utilities/ploc_import.dart';
import 'package:cuicuisine/utilities/wine_pairing.dart';
import 'package:cuicuisine/utilities/wine_pairing_model.dart';

final model = WinePairingModel.fromJson(
  File('assets/wine_pairing/model.json').readAsStringSync(),
  File('assets/wine_pairing/ingredients.json').readAsStringSync(),
);

CellarWine wine(String id, String color, String vintage,
        {int stock = 1, int? from, int? to, List<String> grapes = const [], String region = '', String appellation = ''}) =>
    CellarWine(id: id, name: 'Vin $id', color: color, vintage: vintage, stock: stock, apogeeFrom: from, apogeeTo: to,
        grapes: [...grapes], region: region, appellation: appellation);

/// A cellar like the real one: many reds of different styles, a few whites.
final cellar = [
  wine('beaujolais', 'Rouge', '2019', grapes: ['Gamay'], region: 'Beaujolais', from: 2021),
  wine('pinot', 'Rouge', '2017', grapes: ['Pinot Noir'], region: 'Bourgogne', appellation: 'Volnay', from: 2020),
  wine('bordeaux', 'Rouge', '2012', grapes: ['59% Cabernet Sauvignon', '37% Merlot', '4% Petit Verdot'], region: 'Bordeaux', from: 2018),
  wine('syrah', 'Rouge', '2015', grapes: ['Syrah'], region: 'Vallée du Rhône', from: 2019),
  wine('alsaceRed', 'Rouge', '2018', grapes: ['Pinot Noir'], region: 'Alsace', from: 2020),
  wine('riesling', 'Blanc', '2020', grapes: ['Riesling'], region: 'Alsace'),
  wine('sauvignon', 'Blanc', '2021', grapes: ['Sauvignon'], region: 'Vallée de la Loire'),
  wine('young', 'Rouge', '2022', grapes: ['Syrah'], from: 2030),
];

DishProfile? profileOf(Map<String, double> ingredients, {String recipeName = '', String course = 'main', String custom = ''}) =>
    WinePairing.profile([for (final e in ingredients.entries) DishIngredient(e.key, e.value)],
        recipeName: recipeName, course: course, customCourse: custom, model: model);

List<WineSuggestion> suggest(Map<String, double> ingredients, {List<CellarWine>? wines, String recipeName = '', String course = 'main', String custom = ''}) =>
    WinePairing.suggest(wines ?? cellar, profileOf(ingredients, recipeName: recipeName, course: course, custom: custom),
        year: 2026, model: model);

List<String> pick(Map<String, double> ingredients, {List<CellarWine>? wines, String recipeName = '', String course = 'main', String custom = ''}) =>
    suggest(ingredients, wines: wines, recipeName: recipeName, course: course, custom: custom).map((s) => s.wine.id).toList();

void main() {
  test('ingredients → food categories', () {
    expect(model.categoryOf("gigot d'agneau"), 'lamb');
    expect(model.categoryOf('saumon'), 'rich_fish');
    expect(model.categoryOf('reblochon'), 'soft_cheese');
    expect(model.categoryOf('lardons fumés'), 'cured_meat');
    expect(model.categoryOf('pâtes'), 'pasta');
    expect(model.categoryOf('vin blanc'), 'none', reason: 'cooking wine is no white fish');
    expect(model.categoryOf('pâte brisée'), 'none');
    final p = profileOf({'poulet': 800, 'carottes': 300, 'vin blanc': 200})!;
    expect(p.categories, {'poultry': 1.0}, reason: 'unknown and ignored ingredients do not count');
  });

  test('different dishes get different wines', () {
    expect(pick({"gigot d'agneau": 1500, 'ail': 20}).first, isIn(['bordeaux', 'syrah']));
    expect(pick({'crevettes': 500, 'citron': 50}).first, isIn(['sauvignon', 'riesling']));
    expect(pick({'saumon': 600}).take(2), isNot(contains('bordeaux')), reason: 'no tannic red with salmon');
    expect(pick({"gigot d'agneau": 1500}).first == pick({'moules': 2000}).first, isFalse);
  });

  test('regional dish: its typical wine wins, a red from the same region does not', () {
    final baeckeoffe = {'porc': 500.0, 'agneau': 500.0, 'boeuf': 500.0, 'pommes de terre': 1000.0, 'vin blanc': 500.0};
    final r = pick(baeckeoffe, recipeName: 'Baeckeoffe');
    expect(r.first, 'riesling');
    final p = profileOf(baeckeoffe, recipeName: 'Baeckeoffe')!;
    expect(p.regional?.id, 'alsace');
    expect(WinePairing.typicality(cellar[5], p.regional!), 1);
    expect(WinePairing.typicality(cellar[4], p.regional!), 0, reason: 'a red from Alsace is not typical');
    // even 3 years before its apogee, the typical white comes first
    final early = wine('earlyRiesling', 'Blanc', '2024', grapes: ['Riesling'], region: 'Alsace', from: 2029);
    final s = suggest(baeckeoffe, recipeName: 'Baeckeoffe', wines: [...cellar.where((w) => w.id != 'riesling'), early]);
    expect(s.first.wine.id, 'earlyRiesling');
    expect(pick({'boeuf': 1200, 'lardons': 150}, recipeName: 'Boeuf bourguignon').first, 'pinot');
    // no typical wine in the cellar: still good wines for the dish
    expect(pick({'pommes de terre': 1000, 'reblochon': 450, 'lardons': 200}, recipeName: 'Tartiflette'), isNotEmpty);
  });

  test('sweet wines only with desserts, no dry wine with a dessert', () {
    final sweet = [...cellar, wine('moscato', 'Blanc', '2023', grapes: ['Moscato Bianco'], region: 'Piemonte', appellation: "Moscato d'Asti"),
        wine('liquoreux', 'Liquoreux', '2017', grapes: ['Pinot Gris'], region: 'Alsace')];
    expect(pick({'saumon': 600}, wines: sweet), isNot(contains('liquoreux')));
    expect(pick({'chou': 1000, 'saucisses': 600}, recipeName: 'Choucroute', wines: sweet), isNot(contains('liquoreux')));
    final dessert = pick({'pommes': 800, 'sucre': 80}, course: 'dessert', wines: sweet);
    expect(dessert.first, isIn(['moscato', 'liquoreux']));
    expect(dessert, isNot(contains('bordeaux')));
  });

  test('compatibility percentage', () {
    final lamb = suggest({"gigot d'agneau": 1500});
    expect(lamb.map((s) => s.compatibility), everyElement(inInclusiveRange(60, 100)));
    final sorted = [...lamb.map((s) => s.compatibility)]..sort((a, b) => b.compareTo(a));
    expect(lamb.map((s) => s.compatibility), sorted, reason: 'best first');
    // apogee wins over age
    final notReady = wine('notReady', 'Rouge', '2020', grapes: ['Syrah'], from: 2030);
    final ready = wine('ready', 'Rouge', '2021', grapes: ['Syrah'], from: 2023);
    final a = pick({'agneau': 1000}, wines: [notReady, ready]);
    expect(a.first, 'ready');
  });

  test('apogee score', () {
    CellarWine at(int? from, [int? to]) => wine('x', 'Rouge', '2015', from: from, to: to);
    expect(WinePairing.apogeeScore(at(2020, 2030), 2026), 1, reason: 'in the window');
    expect(WinePairing.apogeeScore(at(2026), 2026), 1, reason: 'window starts this year');
    expect(WinePairing.apogeeScore(at(2015, 2020), 2026), .8, reason: 'past the window');
    expect(WinePairing.apogeeScore(at(null), 2026), .7, reason: 'unknown');
    expect(WinePairing.apogeeScore(at(2027), 2026), .4, reason: '1 year before');
    expect(WinePairing.apogeeScore(at(2028), 2026), .2, reason: '2 years before');
    expect(WinePairing.apogeeScore(at(2029), 2026), 0, reason: '3 years before or more');
  });

  test('rules kept: no match, no ingredient, max 3, no model', () {
    expect(pick({'farine': 200, 'sel': 5}), isEmpty);
    expect(profileOf({}, recipeName: 'Poulet rôti'), isNull, reason: 'no ingredient: the name alone is not enough');
    expect(profileOf({}, recipeName: 'Tarte aux pommes', course: 'dessert'), isNull);
    expect(profileOf({'olives': 100}, course: 'other', custom: 'Apéritif')!.categories, {'appetizer': 1});
    expect(pick({'boeuf': 1000}), isNot(contains('young')), reason: 'apogee far away');
    expect(pick({'boeuf': 1000}).length, lessThanOrEqualTo(3));
    expect(WinePairing.suggest(cellar, profileOf({'boeuf': 1000}), year: 2026, model: null), isEmpty,
        reason: 'model not loaded: no suggestion');
  });

  test('cellars of a wine (for the cellar choice)', () {
    CellarWine at(List<String> locations) => CellarWine(id: 'x', name: 'x', locations: locations);
    expect(at(['Cave · 3/5', 'Cave · 1/1', 'Garage · 2/2']).cellars, {'Cave', 'Garage'});
    expect(at([]).cellars, {CellarWine.noCellar});
  });

  test('"no wine" recipe flag: JSON, update, old data', () {
    Map<String, dynamic> json({bool? noWine}) => {
          'id': 'r', 'name': 'Salade de fruits', 'pictures': [], 'preparationTime': 0, 'cookingTime': 0, 'waitingTime': 0,
          'tags': [], 'quantity': 4, 'recipeIngredients': [], 'steps': [], 'comments': [],
          'creationDate': '2026-01-01T00:00:00Z', 'lastUpdate': '2026-01-01T00:00:00Z', if (noWine != null) 'noWine': noWine,
        };
    expect(Recipe.fromJson(json()).noWine, isFalse, reason: 'recipes from before the flag');
    final r = Recipe.fromJson(json(noWine: true));
    expect(r.noWine, isTrue);
    expect(Recipe.fromRecipeCopy(r).noWine, isTrue);
    r.copyFromUpdate(RecipeUpdate(id: 'r', noWine: false));
    expect(r.noWine, isFalse);
    r.copyFromUpdate(RecipeUpdate(id: 'r', name: 'x'));
    expect(r.noWine, isFalse, reason: 'other updates keep it');
    expect(RecipeUpdate(id: 'r', noWine: true).toJson()['noWine'], isTrue);
    expect(RecipeUpdate(id: 'r').toJson().containsKey('noWine'), isFalse);
  });

  test('PLOC csv', () {
    const vins = 'Nom du vin;Millésime;Couleur;Stock;Stock (en cave);Apogée;Cépages;IdVin\r\n'
        '"Château ""A""; cuvée";2015;Rouge;2;2;2020/2030;Merlot, Cabernet;1\r\n'
        'B;2019;Blanc;0;0;;;2\r\n'
        '"C\r\nsur deux lignes";2018;Rosé;1;1;2021;;3\r\n';
    const caves = 'Nom;Ligne;Colonne;Nom du vin;Millésime;IdVin\r\nCave;3;5;A;2015;1\r\nCave;1;1;B;2019;2\r\n';
    final wines = PlocImport.buildCellar(vins, cellarCsv: caves);
    expect(wines.map((w) => w.id), ['1', '3'], reason: 'stock 0 is not imported');
    expect(wines.first.name, 'Château "A"; cuvée');
    expect(wines.first.grapes, ['Merlot', 'Cabernet']);
    expect((wines.first.apogeeFrom, wines.first.apogeeTo), (2020, 2030));
    expect(wines.first.locations, ['Cave · 3/5']);
    expect(PlocImport.decode([0x4D, 0x9C, 0x75, 0x72, 0x73]), 'Mœurs', reason: 'Windows-1252, not Latin-1');
  });
}
