#!/usr/bin/env python3
"""Builds the wine pairing model shipped with the app (assets/wine_pairing/).

Inputs (tools/data/, not committed):
  - XWines_Full_100K_wines.csv: X-Wines dataset (CC0), https://github.com/rogerioxavier/X-Wines
    Cite: de Azambuja, R.X.; Morais, A.J.; Filipe, V. X-Wines: A Wine Dataset for
    Recommender Systems and Machine Learning. Big Data Cogn. Comput. 2023, 7, 20.
  - off_ingredients.json: Open Food Facts ingredients taxonomy (ODbL), downloaded if missing.

Outputs:
  - assets/wine_pairing/model.json: share of wines going with each food category,
    per grape (and wine type) and per wine type. From X-Wines.
  - assets/wine_pairing/ingredients.json: ingredient name -> food category, from a
    curated list (priority) and the Open Food Facts taxonomy (ODbL: this derived
    file is published under the ODbL, see assets/wine_pairing/README.md).

Usage: python3 tools/build_wine_pairing_model.py
"""

import ast
import csv
import json
import os
import re
import unicodedata
import urllib.request
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, 'tools', 'data')
OUT = os.path.join(ROOT, 'assets', 'wine_pairing')
OFF_URL = 'https://static.openfoodfacts.org/data/taxonomies/ingredients.json'

# ── Food categories (X-Wines "Harmonize" values grouped) ─────────────────────

CATEGORIES = {
    'beef': ['Beef', 'Meat', 'Roast', 'Barbecue', 'Grilled'],
    'lamb': ['Lamb'],
    'veal': ['Veal'],
    'pork': ['Pork'],
    'poultry': ['Poultry', 'Chicken'],
    'game': ['Game Meat', 'Duck'],
    'cured_meat': ['Cured Meat', 'Cold Cuts', 'Ham'],
    'lean_fish': ['Lean Fish', 'Fish', 'Codfish'],
    'rich_fish': ['Rich Fish'],
    'shellfish': ['Shellfish', 'Seafood', 'Sushi', 'Sashimi'],
    'soft_cheese': ['Soft Cheese', 'Mild Cheese', 'Cheese'],
    'hard_cheese': ['Hard Cheese', 'Maturated Cheese', 'Medium-cured Cheese'],
    'goat_cheese': ['Goat Cheese'],
    'blue_cheese': ['Blue Cheese'],
    'mushrooms': ['Mushrooms'],
    'spicy': ['Spicy Food', 'Asian Food', 'Curry Chicken'],
    'pasta': ['Pasta', 'Lasagna', 'Tagliatelle', 'Pizza', 'Risotto'],
    'vegetarian': ['Vegetarian', 'Salad', 'Beans', 'Eggplant Parmigiana', 'Tomato Dishes'],
    'appetizer': ['Appetizer', 'Snack', 'Aperitif'],
    'sweet_dessert': ['Sweet Dessert', 'Dessert', 'Cake', 'Cookies', 'Chocolate', 'Citric Dessert', 'Spiced Fruit Cake'],
    'fruit_dessert': ['Fruit Dessert', 'Fruit', 'Dried Fruits'],
}
HARMONIZE_TO_CATEGORY = {h: c for c, hs in CATEGORIES.items() for h in hs}
MIN_WINES = 15  # below, a grape's statistics are not used


def norm(s):
    s = unicodedata.normalize('NFKD', s.lower())
    s = ''.join(c for c in s if not unicodedata.combining(c))
    return re.sub(r'\s+', ' ', re.sub(r'[^a-z ]', ' ', s)).strip()


COLOR_WORDS = {'noir', 'blanc', 'bianco', 'giallo', 'rosa', 'gris', 'grigio', 'nero', 'tinto', 'blanco', 'rouge'}


def grape_aliases(name):
    """'Muscat/Moscato Bianco' -> {'muscat', 'moscato bianco', 'moscato'};
    'Gamay Noir' -> {'gamay noir', 'gamay'}. 'Pinot Gris' keeps its name."""
    aliases = set()
    for part in name.split('/'):
        n = norm(part)
        if not n:
            continue
        aliases.add(n)
        words = n.split()
        # drop a trailing color word unless it is part of the variety (pinot gris/noir/blanc)
        if len(words) > 1 and words[-1] in COLOR_WORDS and words[0] != 'pinot':
            aliases.add(' '.join(words[:-1]))
    return aliases


def build_model():
    path = os.path.join(DATA, 'XWines_Full_100K_wines.csv')
    by_grape = defaultdict(lambda: defaultdict(lambda: [0, defaultdict(int)]))  # alias -> type -> [n, counts]
    by_type = defaultdict(lambda: [0, defaultdict(int)])
    with open(path, encoding='utf-8') as f:
        for row in csv.DictReader(f):
            wine_type = row['Type']
            cats = {HARMONIZE_TO_CATEGORY[h] for h in ast.literal_eval(row['Harmonize']) if h in HARMONIZE_TO_CATEGORY}
            if not cats:
                continue
            entry = by_type[wine_type]
            entry[0] += 1
            for c in cats:
                entry[1][c] += 1
            grapes = ast.literal_eval(row['Grapes'])
            for g in grapes:
                for alias in grape_aliases(g):
                    e = by_grape[alias][wine_type]
                    e[0] += 1
                    for c in cats:
                        e[1][c] += 1

    def shares(entry):
        n, counts = entry
        return {c: round(counts[c] / n, 3) for c in CATEGORIES if counts.get(c)}

    model = {
        'source': 'X-Wines (CC0) - de Azambuja et al., Big Data Cogn. Comput. 2023, 7, 20',
        'categories': list(CATEGORIES),
        'types': {t: {'n': e[0], 'shares': shares(e)} for t, e in by_type.items()},
        'grapes': {
            alias: {t: {'n': e[0], 'shares': shares(e)} for t, e in types.items() if e[0] >= MIN_WINES}
            for alias, types in by_grape.items()
        },
    }
    model['grapes'] = {a: t for a, t in model['grapes'].items() if t}
    return model


# ── Ingredients ─────────────────────────────────────────────────────────────

# Curated names (FR + EN), they win over the taxonomy.
# names known not to be a food category for the pairing (kept so the taxonomy does not match them)
IGNORED = 'none'

CURATED = {
    'beef': ['boeuf', 'bœuf', 'boeuf haché', 'viande hachée', 'steak', 'entrecôte', 'bavette', 'faux-filet',
             'côte de boeuf', 'paleron', 'joue de boeuf', 'gîte', 'macreuse', 'rumsteck', 'beef', 'ground beef', 'steak haché'],
    'lamb': ['agneau', 'gigot', "gigot d'agneau", 'épaule d\'agneau', 'souris d\'agneau', 'mouton', 'lamb', 'mutton'],
    'veal': ['veau', 'blanquette', 'tendron', 'osso buco', 'escalope de veau', 'veal'],
    'pork': ['porc', 'filet mignon', 'rôti de porc', 'côte de porc', 'échine', 'travers de porc', 'poitrine de porc', 'pork'],
    'poultry': ['poulet', 'blanc de poulet', 'cuisse de poulet', 'volaille', 'dinde', 'pintade', 'chapon', 'caille',
                'lapin', 'coquelet', 'chicken', 'turkey', 'rabbit'],
    'game': ['canard', 'magret', 'magret de canard', 'confit de canard', 'gibier', 'chevreuil', 'sanglier', 'cerf',
             'biche', 'lièvre', 'faisan', 'pigeon', 'oie', 'duck', 'venison', 'goose'],
    'cured_meat': ['jambon', 'jambon cru', 'jambon blanc', 'lardon', 'lardons', 'lard', 'saucisse', 'saucisson',
                   'chorizo', 'bacon', 'pancetta', 'merguez', 'chipolata', 'boudin', 'andouillette', 'rillettes',
                   'knack', 'saucisse de morteau', 'saucisse de montbéliard', 'diot', 'coppa', 'ham', 'sausage'],
    'lean_fish': ['poisson', 'cabillaud', 'colin', 'lieu', 'merlu', 'sole', 'bar', 'dorade', 'lotte', 'rouget',
                  'merlan', 'églefin', 'haddock', 'turbot', 'raie', 'morue', 'brandade', 'fish', 'cod'],
    'rich_fish': ['saumon', 'saumon fumé', 'thon', 'sardine', 'maquereau', 'anchois', 'hareng', 'truite', 'anguille',
                  'salmon', 'tuna', 'trout', 'mackerel'],
    'shellfish': ['crevette', 'gambas', 'moule', 'moules', 'huître', 'saint-jacques', 'noix de saint-jacques', 'crabe',
                  'homard', 'langouste', 'langoustine', 'calamar', 'encornet', 'poulpe', 'seiche', 'bulot', 'surimi',
                  'shrimp', 'prawn', 'mussel', 'oyster', 'scallop', 'lobster', 'crab'],
    'soft_cheese': ['reblochon', 'camembert', 'brie', 'munster', 'mont d\'or', 'vacherin', 'raclette', 'fromage à raclette',
                    'mozzarella', 'burrata', 'ricotta', 'mascarpone', 'fromage frais', 'saint-marcellin', 'époisses',
                    'saint-nectaire', 'morbier', 'tomme', 'tomme de savoie', 'cheese'],
    'hard_cheese': ['comté', 'gruyère', 'emmental', 'beaufort', 'parmesan', 'cantal', 'abondance', 'mimolette',
                    'pecorino', 'fromage râpé', 'fromage', 'parmigiano'],
    'goat_cheese': ['chèvre', 'fromage de chèvre', 'bûche de chèvre', 'crottin de chavignol', 'feta', 'goat cheese'],
    'blue_cheese': ['roquefort', 'bleu', "bleu d'auvergne", "fourme d'ambert", 'gorgonzola', 'stilton', 'blue cheese'],
    'mushrooms': ['champignon', 'champignon de paris', 'champignons', 'cèpe', 'girolle', 'morille', 'truffe',
                  'pleurote', 'shiitake', 'mushroom'],
    'spicy': ['curry', 'piment', "piment d'espelette", 'gingembre', 'cumin', 'ras el hanout', 'colombo', 'harissa',
              'garam masala', 'citronnelle', 'sauce soja', 'lait de coco', 'chili', 'ginger', 'paprika fumé'],
    'pasta': ['pâtes', 'spaghetti', 'tagliatelle', 'penne', 'lasagne', 'ravioli', 'gnocchi', 'risotto', 'riz arborio',
              'pasta'],
    'vegetarian': ['tomate', 'courgette', 'aubergine', 'poivron', 'épinard', 'lentille', 'pois chiche', 'haricot',
                   'tofu', 'tomato', 'zucchini', 'eggplant'],
    'sweet_dessert': ['chocolat', 'chocolat noir', 'cacao', 'caramel', 'praliné', 'pâte à tartiner', 'chocolate'],
    'fruit_dessert': ['pomme', 'poire', 'fraise', 'framboise', 'abricot', 'pêche', 'cerise', 'prune', 'mirabelle',
                      'rhubarbe', 'myrtille', 'citron', 'orange', 'apple', 'pear', 'strawberry'],
    # appetizer-like rich starters
    'appetizer': ['foie gras', 'terrine', 'blini', 'tapenade', 'houmous'],
    # not a food for the pairing: cooking wine and spirits, doughs, stocks ("vin blanc" is no white fish)
    IGNORED: ['vin', 'vin blanc', 'vin rouge', 'vin rosé', 'vin jaune', 'vin cuit', 'porto', 'madère', 'cognac',
              'armagnac', 'calvados', 'rhum', 'kirsch', 'bière', 'cidre', 'champagne', 'marsala', 'wine', 'beer',
              'pâte brisée', 'pâte feuilletée', 'pâte sablée', 'pâte à pizza', 'pâte à pain', 'pâte filo',
              'bouillon', 'fumet', 'fumet de poisson', 'fond de veau', 'fond de volaille', 'bouillon de volaille',
              'bouillon de boeuf', 'blanc', 'blanc d\'oeuf', 'blancs d\'oeufs', 'sauce worcestershire'],
}

# Open Food Facts ancestors -> category, checked in this order (most specific first).
OFF_ANCESTORS = [
    ('en:blue-cheese', 'blue_cheese'), ('en:goat-cheese', 'goat_cheese'), ('en:soft-cheese', 'soft_cheese'),
    ('en:hard-cheese', 'hard_cheese'), ('en:cheese', 'hard_cheese'),
    ('en:ham', 'cured_meat'), ('en:sausage', 'cured_meat'), ('en:bacon', 'cured_meat'),
    ('en:duck', 'game'), ('en:duck-meat', 'game'), ('en:venison', 'game'), ('en:wild-boar', 'game'),
    ('en:rabbit', 'poultry'), ('en:poultry', 'poultry'),
    ('en:veal', 'veal'), ('en:lamb', 'lamb'), ('en:mutton', 'lamb'), ('en:beef', 'beef'), ('en:pork', 'pork'),
    ('en:oily-fish', 'rich_fish'), ('en:salmon', 'rich_fish'), ('en:crustacean', 'shellfish'),
    ('en:mollusc', 'shellfish'), ('en:fish', 'lean_fish'),
    ('en:mushroom', 'mushrooms'), ('en:chili-pepper', 'spicy'), ('en:pasta', 'pasta'), ('en:chocolate', 'sweet_dessert'),
]
NOISE_FIRST_WORDS = {'de', 'du', 'des', 'au', 'aux', 'a', 'à', 'en', 'et', 'with', 'of', 'and', 'raw', 'halal', 'bio'}
NOT_FOR_WINE = ['fromage blanc', 'fromage frais', 'faisselle', 'petit suisse', 'petit-suisse', 'yaourt', 'yogurt',
                'cottage', 'cream cheese', 'fondu', 'à tartiner', 'spread', 'extract', 'extrait', 'arôme', 'flavour',
                'flavor', 'bouillon', 'stock', 'powder', 'poudre']

# Generic heads removed to get the usual name: "fromage reblochon" -> "reblochon".
GENERIC_HEADS = ['fromage de ', 'fromage ', 'viande de ', 'viande ', 'filet de ', 'filets de ', 'poisson ']


def load_off():
    path = os.path.join(DATA, 'off_ingredients.json')
    if not os.path.exists(path):
        print('downloading', OFF_URL)
        urllib.request.urlretrieve(OFF_URL, path)
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def build_ingredients():
    taxonomy = load_off()
    cache = {}

    def category_of(node_id, depth=0):
        if node_id in cache:
            return cache[node_id]
        result = None
        if depth < 12:
            for ancestor, category in OFF_ANCESTORS:
                if node_id == ancestor:
                    result = category
                    break
            if result is None:
                for parent in taxonomy.get(node_id, {}).get('parents', []):
                    result = category_of(parent, depth + 1)
                    if result:
                        break
        cache[node_id] = result
        return result

    # one dictionary: matching does not depend on the language
    names = {}
    for node_id, node in taxonomy.items():
        category = category_of(node_id)
        if not category:
            continue
        for lang in ('fr', 'en'):
            name = node.get('name', {}).get(lang)
            if not name or ':' in name:
                continue
            name = name.strip().lower()
            names.setdefault(name, category)
            for head in GENERIC_HEADS:
                if name.startswith(head) and len(name) > len(head) + 2:
                    names.setdefault(name[len(head):], category)
    # taxonomy noise: fragments ("au lait de vache...") and fresh dairy that is no cheese for wine
    def noise(name):
        return name.split(' ')[0] in NOISE_FIRST_WORDS or any(w in name for w in NOT_FOR_WINE)
    names = {n: c for n, c in names.items() if not noise(n)}
    # curated names win over the taxonomy
    for category, words in CURATED.items():
        for w in words:
            names[w.lower()] = category
    return names


def main():
    os.makedirs(OUT, exist_ok=True)
    model = build_model()
    ingredients = build_ingredients()
    ingredients = {'license': 'ODbL 1.0 (derived from the Open Food Facts ingredients taxonomy) + curated names',
                   'names': dict(sorted(ingredients.items()))}
    with open(os.path.join(OUT, 'model.json'), 'w', encoding='utf-8') as f:
        json.dump(model, f, ensure_ascii=False, separators=(',', ':'))
    with open(os.path.join(OUT, 'ingredients.json'), 'w', encoding='utf-8') as f:
        json.dump(ingredients, f, ensure_ascii=False, separators=(',', ':'))
    print('grapes:', len(model['grapes']), '| types:', {t: v['n'] for t, v in model['types'].items()})
    print('ingredient names:', len(ingredients['names']))
    for name in ('model.json', 'ingredients.json'):
        print(name, os.path.getsize(os.path.join(OUT, name)) // 1024, 'KB')


if __name__ == '__main__':
    main()
