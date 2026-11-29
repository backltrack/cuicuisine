/// Seasonal fruits and vegetables (metropolitan France, indicative months).
library;

enum ProduceKind { fruit, vegetable }

class Produce {
  final String fr;
  final String en;
  final ProduceKind kind;

  /// Months of the season, 1 = January.
  final Set<int> months;

  const Produce(this.fr, this.en, this.kind, this.months);

  String name(String locale) => locale == 'fr' ? fr : en;

  bool inSeason(int month) => months.contains(month);

  /// Available all year (stored or grown under shelter): does not make a recipe "seasonal".
  bool get allYear => months.length == 12;
}

const _all = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12};
const _v = ProduceKind.vegetable;
const _f = ProduceKind.fruit;

const List<Produce> seasonalProduce = [
  // vegetables
  Produce('ail', 'garlic', _v, {6, 7, 8, 9, 10}),
  Produce('artichaut', 'artichoke', _v, {5, 6, 7, 8, 9}),
  Produce('asperge', 'asparagus', _v, {4, 5, 6}),
  Produce('aubergine', 'eggplant', _v, {6, 7, 8, 9}),
  Produce('betterave', 'beetroot', _v, {1, 2, 3, 6, 7, 8, 9, 10, 11, 12}),
  Produce('blette', 'chard', _v, {6, 7, 8, 9, 10, 11}),
  Produce('brocoli', 'broccoli', _v, {6, 7, 8, 9, 10, 11}),
  Produce('carotte', 'carrot', _v, _all),
  Produce('céleri-rave', 'celeriac', _v, {1, 2, 3, 9, 10, 11, 12}),
  Produce('céleri', 'celery', _v, {6, 7, 8, 9, 10, 11}),
  Produce('champignon', 'mushroom', _v, _all),
  Produce('chou', 'cabbage', _v, {1, 2, 3, 9, 10, 11, 12}),
  Produce('chou de bruxelles', 'brussels sprout', _v, {1, 2, 10, 11, 12}),
  Produce('chou-fleur', 'cauliflower', _v, {1, 2, 3, 4, 9, 10, 11, 12}),
  Produce('concombre', 'cucumber', _v, {5, 6, 7, 8, 9}),
  Produce('courge', 'squash', _v, {1, 2, 9, 10, 11, 12}),
  Produce('potiron', 'pumpkin', _v, {1, 2, 9, 10, 11, 12}),
  Produce('courgette', 'zucchini', _v, {6, 7, 8, 9}),
  Produce('endive', 'endive', _v, {1, 2, 3, 4, 10, 11, 12}),
  Produce('épinard', 'spinach', _v, {3, 4, 5, 9, 10, 11}),
  Produce('fenouil', 'fennel', _v, {6, 7, 8, 9, 10}),
  Produce('haricot vert', 'green bean', _v, {6, 7, 8, 9}),
  Produce('laitue', 'lettuce', _v, {4, 5, 6, 7, 8, 9, 10}),
  Produce('mâche', "lamb's lettuce", _v, {1, 2, 3, 10, 11, 12}),
  Produce('navet', 'turnip', _v, {1, 2, 3, 10, 11, 12}),
  Produce('oignon', 'onion', _v, _all),
  Produce('panais', 'parsnip', _v, {1, 2, 3, 10, 11, 12}),
  Produce('petit pois', 'pea', _v, {5, 6, 7}),
  Produce('poireau', 'leek', _v, {1, 2, 3, 4, 9, 10, 11, 12}),
  Produce('poivron', 'bell pepper', _v, {7, 8, 9, 10}),
  Produce('pomme de terre', 'potato', _v, _all),
  Produce('radis', 'radish', _v, {3, 4, 5, 6, 7}),
  Produce('tomate', 'tomato', _v, {6, 7, 8, 9}),
  Produce('topinambour', 'jerusalem artichoke', _v, {1, 2, 3, 10, 11, 12}),
  // fruits
  Produce('abricot', 'apricot', _f, {6, 7, 8}),
  Produce('cerise', 'cherry', _f, {5, 6, 7}),
  Produce('châtaigne', 'chestnut', _f, {10, 11, 12}),
  Produce('citron', 'lemon', _f, {1, 2, 3, 4, 12}),
  Produce('clémentine', 'clementine', _f, {1, 2, 11, 12}),
  Produce('coing', 'quince', _f, {9, 10, 11}),
  Produce('figue', 'fig', _f, {8, 9, 10}),
  Produce('fraise', 'strawberry', _f, {4, 5, 6, 7}),
  Produce('framboise', 'raspberry', _f, {6, 7, 8, 9}),
  Produce('groseille', 'redcurrant', _f, {6, 7, 8}),
  Produce('kiwi', 'kiwi', _f, {1, 2, 3, 4, 11, 12}),
  Produce('melon', 'melon', _f, {6, 7, 8, 9}),
  Produce('mirabelle', 'mirabelle plum', _f, {8, 9}),
  Produce('mûre', 'blackberry', _f, {8, 9}),
  Produce('myrtille', 'blueberry', _f, {7, 8, 9}),
  Produce('noix', 'walnut', _f, {9, 10, 11, 12}),
  Produce('orange', 'orange', _f, {1, 2, 3, 4, 11, 12}),
  Produce('pamplemousse', 'grapefruit', _f, {1, 2, 3, 4, 11, 12}),
  Produce('pastèque', 'watermelon', _f, {7, 8}),
  Produce('pêche', 'peach', _f, {6, 7, 8, 9}),
  Produce('poire', 'pear', _f, {1, 2, 3, 8, 9, 10, 11, 12}),
  Produce('pomme', 'apple', _f, {1, 2, 3, 4, 8, 9, 10, 11, 12}),
  Produce('prune', 'plum', _f, {7, 8, 9}),
  Produce('raisin', 'grape', _f, {8, 9, 10}),
  Produce('rhubarbe', 'rhubarb', _f, {4, 5, 6}),
];
