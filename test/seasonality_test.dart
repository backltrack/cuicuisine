import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/utilities/seasonality.dart';

void main() {
  String? p(String name) => Seasonality.produceOf(name)?.fr;

  test('ingredient names to produce', () {
    expect(p('Tomates cerises'), 'tomate');
    expect(p('pomme de terre à chair ferme'), 'pomme de terre');
    expect(p('Pommes'), 'pomme');
    expect(p('chou de Bruxelles'), 'chou de bruxelles');
    expect(p('chou-fleur'), 'chou-fleur');
    expect(p('courgettes'), 'courgette');
    expect(p('jus de citron'), 'citron');
    expect(p('strawberries'), 'fraise');
    expect(p('concentré de tomate'), isNull);
    expect(p('raisins secs'), isNull);
    expect(p('noix de muscade'), isNull);
    expect(p('farine'), isNull);
  });

  test('months', () {
    expect(Seasonality.producesOfMonth(12).map((e) => e.fr), containsAll(['poireau', 'clémentine', 'châtaigne']));
    expect(Seasonality.producesOfMonth(12).map((e) => e.fr), isNot(contains('tomate')));
    expect(Seasonality.producesOfMonth(7).map((e) => e.fr), containsAll(['tomate', 'abricot', 'courgette']));
  });
}
