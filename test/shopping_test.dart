import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/models/local_model.dart';
import 'package:cuicuisine/models/shopping_model.dart';
import 'package:cuicuisine/utilities/aisle_resolver.dart';
import 'package:cuicuisine/utilities/shopping_merger.dart';

void main() {
  group('aisles', () {
    final r = AisleResolver(locale: 'fr', user: AppUser(name: 'a', email: 'a'));
    test('default dictionary', () {
      expect(r.aisleFor('tomates'), 'Fruits et légumes');
      expect(r.aisleFor('pomme de terre à chair ferme'), 'Fruits et légumes');
      expect(r.aisleFor('allumette de lardon fumé'), 'Boucherie et charcuterie');
      expect(r.aisleFor('crème fraîche épaisse'), 'Crèmerie et frais');
      expect(r.aisleFor('Œufs'), 'Crèmerie et frais');
      expect(r.aisleFor('noix de muscade'), 'Épices et condiments');
      expect(r.aisleFor('coulis de tomate'), 'Épicerie salée');
      expect(r.aisleFor('huile d\'olive'), 'Épicerie salée');
      expect(r.aisleFor('sucre vanillé'), 'Épicerie sucrée');
      expect(r.aisleFor('vin blanc sec'), 'Boissons');
      expect(r.aisleFor('papier toilette'), 'Hygiène et maison');
      expect(r.aisleFor('poivron rouge'), 'Fruits et légumes');
      expect(r.aisleFor('poivre'), 'Épices et condiments');
      expect(r.aisleFor('truc inconnu'), 'Autre');
    });
    test('user choice wins, deleted aisle falls back', () {
      final u = AisleResolver(locale: 'fr', user: AppUser(name: 'a', email: 'a',
          aisles: ['Primeur', 'Frais', 'Divers'], ingredientAisles: {'tomate': 'Primeur'}));
      expect(u.aisleFor('Tomates'), 'Primeur');
      expect(u.aisleFor('beurre'), 'Divers'); // "Crèmerie et frais" not in user aisles
    });
  });

  group('merge', () {
    final m = ShoppingMerger(Unit('fr'));
    ShoppingItem item(String name, double? q, String unit, {bool checked = false}) =>
        ShoppingItem(name: name, quantity: q, unit: unit, checked: checked);
    ShoppingCandidate cand(String name, double? q, String unit, {double density = 0}) =>
        ShoppingCandidate(name: name, quantity: q, unit: unit, density: density, aisle: 'x',
            source: ShoppingSource(recipeId: 'r', recipeName: 'Quiche'));

    test('same unit and same family are summed', () {
      final farine = item('farine', 200, 'g');
      final lait = item('lait', 1, 'L');
      final plans = m.plan([cand('Farine', 300, 'g'), cand('lait', 20, 'cL')], [farine, lait]);
      expect(plans.map((p) => p.kind), [MergeKind.merge, MergeKind.merge]);
      final out = m.apply(plans);
      expect(out.firstWhere((i) => i.id == farine.id).quantity, 500);
      expect(out.firstWhere((i) => i.id == lait.id).quantity, closeTo(1.2, 1e-9));
      expect(out.firstWhere((i) => i.id == farine.id).sources.single.recipeName, 'Quiche');
      expect(farine.quantity, 200, reason: 'existing item must not be modified in place');
    });

    test('mass vs volume with density asks, without density separates', () {
      final lait = item('lait', 200, 'g');
      final plans = m.plan([cand('lait', 10, 'cL', density: 1.03), cand('oeufs', 3, 'none')],
          [lait, item('oeuf', 2, 'none')]);
      expect(plans[0].kind, MergeKind.ask);
      expect(plans[1].kind, MergeKind.merge);
      plans[0].acceptMerge = false;
      expect(m.apply(plans).length, 2, reason: 'separate line for lait + merged oeufs');
      final p2 = m.plan([cand('sel', 1, 'pincée')], [item('sel', null, 'g')]);
      expect(p2.single.kind, MergeKind.separate);
    });

    test('checked items are not merged, duplicates in the batch are grouped', () {
      final plans = m.plan([cand('beurre', 30, 'g'), cand('beurre', 20, 'g')], [item('beurre', 100, 'g', checked: true)]);
      expect(plans.single.kind, MergeKind.add);
      expect(m.apply(plans).single.quantity, 50);
    });

    test('same family in the same batch is summed, in the unit of the biggest part', () {
      // two recipes of a menu: 20 cL + 100 mL of milk → one line
      final lait = m.apply(m.plan([cand('lait', 20, 'cL'), cand('Lait', 100, 'mL')], []));
      expect(lait.single.unit, 'cL');
      expect(lait.single.quantity, closeTo(30, 1e-9));
      final cuillere = m.apply(m.plan([cand('huile', 2, 'cac'), cand('huile', 50, 'cL')], []));
      expect((cuillere.single.unit, cuillere.single.quantity), ('cL', 51.0));
      final farine = m.apply(m.plan([cand('farine', 200, 'g'), cand('farine', 1, 'kg')], []));
      expect((farine.single.unit, farine.single.quantity), ('kg', 1.2));
      // mass vs volume is not mixed silently inside a batch
      expect(m.apply(m.plan([cand('lait', 20, 'cL', density: 1.03), cand('lait', 100, 'g')], [])).length, 2);
    });

    test('units ignore case and the language of spoon units', () {
      expect(m.canonicalUnit('ml'), 'mL');
      expect(m.canonicalUnit('tsp'), 'cac');
      expect(m.canonicalUnit('KG'), 'kg');
      expect(m.canonicalUnit(''), 'none');
      expect(m.canonicalUnit('sachet'), 'sachet');
      final lait = item('lait', 50, 'cL');
      final plans = m.plan([cand('lait', 100, 'ml')], [lait]);
      expect(plans.single.kind, MergeKind.merge);
      expect(m.apply(plans).single.quantity, closeTo(60, 1e-9));
      expect(m.plan([cand('sucre', 1, 'tsp')], [item('sucre', 2, 'cac')]).single.factor, 1);
    });

    test('no quantity stays without quantity', () {
      final sel = item('sel', null, 'none');
      final out = m.apply(m.plan([cand('sel', 0, 'none')], [sel]));
      expect(out.single.quantity, isNull);
    });
  });

  test('an ingredient of several recipes added together lists them all', () {
    final m = ShoppingMerger(Unit('fr'));
    ShoppingCandidate c(String recipe) => ShoppingCandidate(name: 'beurre', quantity: 50, unit: 'g', aisle: 'x',
        source: ShoppingSource(recipeId: recipe, recipeName: recipe));
    // new line
    final added = m.apply(m.plan([c('Quiche'), c('Tarte'), c('Crumble'), c('Tarte')], []));
    expect(added.single.quantity, 200);
    expect(added.single.sources.map((s) => s.recipeName), ['Quiche', 'Tarte', 'Crumble']);
    // merged into an existing line
    final existing = ShoppingItem(name: 'beurre', quantity: 100, unit: 'g',
        sources: [ShoppingSource(recipeId: 'Cake', recipeName: 'Cake')]);
    final merged = m.apply(m.plan([c('Quiche'), c('Tarte')], [existing]));
    expect(merged.single.quantity, 200);
    expect(merged.single.sources.map((s) => s.recipeName), ['Cake', 'Quiche', 'Tarte']);
  });
}
