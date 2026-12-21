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
