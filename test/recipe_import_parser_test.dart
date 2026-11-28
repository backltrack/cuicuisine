import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/models/local_model.dart';
import 'package:cuicuisine/utilities/recipe_import_parser.dart';

void main() {
  final p = RecipeImportParser(Unit('fr'));

  void expectLine(String line, double? q, String unit, String name, {String? unsupported}) {
    final r = p.parseLine(line);
    expect([r.quantity, r.unit, r.name, r.unsupportedUnit], [q, unit, name, unsupported], reason: line);
  }

  test('ingredient lines from the 4 target sites', () {
    // Marmiton
    expectLine('200 g de pâtes brisées', 200, 'g', 'pâtes brisées');
    expectLine('3 oeufs', 3, 'none', 'oeufs');
    expectLine('20 cl de crème fraîche', 20, 'cL', 'crème fraîche');
    expectLine('muscade', null, 'none', 'muscade');
    // 750g
    expectLine('1 c. à s. de sauce soja', 1, 'cas', 'sauce soja');
    expectLine('1 sachet de pâte à ravioli gyoza', 1, 'none', 'pâte à ravioli gyoza', unsupported: 'sachet');
    expectLine('1 gousse d\'ail', 1, 'none', 'ail', unsupported: 'gousse');
    expectLine('Huile de soja ou huile végétale', null, 'none', 'huile de soja ou huile végétale');
    // Journal des Femmes
    expectLine('50 cl lait', 50, 'cL', 'lait');
    expectLine('3 unité oeuf entier', 3, 'none', 'oeuf entier');
    // Cuisine AZ
    expectLine('1.5 kg Pomme de terre à chair ferme', 1.5, 'kg', 'pomme de terre à chair ferme');
    expectLine('3 Oignon(s)', 3, 'none', 'oignon');
    expectLine('3 c. à soupe Huile', 3, 'cas', 'huile');
    expectLine('1 pincée(s) Noix de muscade', 1, 'pincée', 'noix de muscade');
    expectLine('1 verre(s) Vin blanc sec', 1, 'verre', 'vin blanc sec');
    expectLine('10 grain Poivre blanc', 10, 'none', 'poivre blanc', unsupported: 'grain');
    // misc
    expectLine('1/2 citron', .5, 'none', 'citron');
    expectLine('1 1/2 tasse de farine', 1.5, 'tasse', 'farine');
    expectLine('½ l de lait', .5, 'L', 'lait');
    expectLine('2-3 gousses d\'ail', 2, 'none', 'ail', unsupported: 'gousses');
    expectLine('1 dl de crème', 10, 'cL', 'crème');
    expectLine('2 lardons', 2, 'none', 'lardons');
  });

  test('durations and yield', () {
    expect(RecipeImportParser.isoDurationToMinutes('PT1H5M'), 65);
    expect(RecipeImportParser.isoDurationToMinutes('PT0H10M'), 10);
    expect(RecipeImportParser.isoDurationToMinutes(''), 0);
    expect(RecipeImportParser.parseYield('4 personnes'), (4, 'personnes'));
    expect(RecipeImportParser.parseYield('6'), (6, ''));
  });

  test('matching', () {
    final book = [
      BookIngredient(id: '1', name: 'œuf'),
      BookIngredient(id: '2', name: 'pâte brisée'),
      BookIngredient(id: '3', name: 'lardon'),
      BookIngredient(id: '4', name: 'crème fraîche'),
    ];
    expect(RecipeImportParser.exactMatch('oeufs', book)?.id, '1');
    expect(RecipeImportParser.exactMatch('pâtes brisées', book)?.id, '2');
    expect(RecipeImportParser.exactMatch('allumette de lardon fumé', book), isNull);
    expect(RecipeImportParser.suggestions('allumette de lardon fumé', book).first.id, '3');
  });
}
