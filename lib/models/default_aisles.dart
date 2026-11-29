/// Built-in shopping aisles and the default aisle of common ingredients (FR + EN).
/// Users start from these and customize their own aisles and ingredient→aisle map.
library;

/// Default aisles, in store order. Keys are stable, names are per locale.
const List<String> defaultAisleKeys = [
  'fruits_vegetables',
  'butcher',
  'fish',
  'dairy',
  'bakery',
  'pantry',
  'sweet',
  'spices',
  'frozen',
  'drinks',
  'household',
  'other',
];

const Map<String, Map<String, String>> _aisleNames = {
  'fr': {
    'fruits_vegetables': 'Fruits et légumes',
    'butcher': 'Boucherie et charcuterie',
    'fish': 'Poissonnerie',
    'dairy': 'Crèmerie et frais',
    'bakery': 'Boulangerie',
    'pantry': 'Épicerie salée',
    'sweet': 'Épicerie sucrée',
    'spices': 'Épices et condiments',
    'frozen': 'Surgelés',
    'drinks': 'Boissons',
    'household': 'Hygiène et maison',
    'other': 'Autre',
  },
  'en': {
    'fruits_vegetables': 'Fruits & vegetables',
    'butcher': 'Meat',
    'fish': 'Fish & seafood',
    'dairy': 'Dairy & chilled',
    'bakery': 'Bakery',
    'pantry': 'Pantry',
    'sweet': 'Baking & sweets',
    'spices': 'Spices & condiments',
    'frozen': 'Frozen',
    'drinks': 'Drinks',
    'household': 'Household',
    'other': 'Other',
  },
};

String defaultAisleName(String key, String locale) =>
    (_aisleNames[locale] ?? _aisleNames['en']!)[key] ?? key;

List<String> defaultAisleNames(String locale) =>
    defaultAisleKeys.map((k) => defaultAisleName(k, locale)).toList();

/// Ingredient keywords per aisle, written naturally: they are normalized
/// (lowercase, no accents, singular, no articles) before matching.
/// The longest keyword found in the ingredient name wins
/// ("pomme de terre" beats "pomme", "noix de muscade" beats "noix").
const Map<String, List<String>> defaultAisleKeywords = {
  'fruits_vegetables': [
    'tomate', 'tomate cerise', 'oignon', 'oignon rouge', 'ail', 'échalote', 'carotte', 'pomme de terre',
    'courgette', 'aubergine', 'poivron', 'salade', 'laitue', 'épinard', 'chou', 'chou-fleur',
    'chou chinois', 'brocoli', 'poireau', 'céleri', 'concombre', 'radis', 'champignon', 'haricot vert',
    'petit pois', 'citron', 'citron vert', 'orange', 'pomme', 'poire', 'banane', 'fraise', 'framboise',
    'myrtille', 'raisin', 'pêche', 'abricot', 'cerise', 'ananas', 'mangue', 'kiwi', 'avocat', 'persil',
    'ciboulette', 'coriandre', 'basilic', 'menthe', 'thym', 'romarin', 'aneth', 'estragon', 'gingembre',
    'potiron', 'courge', 'butternut', 'patate douce', 'navet', 'betterave', 'fenouil', 'artichaut',
    'asperge', 'endive', 'mâche', 'roquette', 'pamplemousse', 'melon', 'pastèque', 'rhubarbe', 'figue',
    'prune', 'mirabelle', 'clémentine', 'mandarine', 'grenade', 'citronnelle', 'piment frais',
    'tomato', 'onion', 'garlic', 'shallot', 'carrot', 'potato', 'zucchini', 'eggplant', 'bell pepper',
    'lettuce', 'spinach', 'cabbage', 'broccoli', 'leek', 'celery', 'cucumber', 'mushroom', 'lemon',
    'lime', 'apple', 'pear', 'banana', 'strawberry', 'raspberry', 'blueberry', 'grape', 'peach',
    'apricot', 'cherry', 'pineapple', 'mango', 'avocado', 'parsley', 'chive', 'cilantro', 'basil',
    'mint', 'thyme', 'rosemary', 'ginger', 'pumpkin', 'sweet potato', 'beetroot', 'asparagus',
  ],
  'butcher': [
    'lardon', 'jambon', 'jambon cru', 'poulet', 'blanc de poulet', 'boeuf', 'boeuf haché', 'veau',
    'porc', 'agneau', 'dinde', 'canard', 'magret', 'saucisse', 'chorizo', 'bacon', 'viande',
    'viande hachée', 'steak', 'escalope', 'merguez', 'chipolata', 'rôti', 'saucisson', 'pancetta',
    'rosette', 'lapin', 'côte de porc', 'filet mignon', 'gésier',
    'chicken', 'beef', 'ground beef', 'pork', 'lamb', 'ham', 'sausage', 'turkey', 'duck', 'meat',
  ],
  'fish': [
    'saumon', 'saumon fumé', 'thon', 'cabillaud', 'crevette', 'moule', 'poisson', 'colin', 'truite',
    'sardine', 'maquereau', 'lieu', 'merlu', 'sole', 'dorade', 'bar', 'calamar', 'saint-jacques',
    'crabe', 'homard', 'anchois', 'surimi', 'haddock',
    'salmon', 'tuna', 'cod', 'shrimp', 'prawn', 'fish', 'mussel', 'crab',
  ],
  'dairy': [
    'lait', 'beurre', 'beurre doux', 'beurre demi-sel', 'crème', 'crème fraîche', 'crème liquide',
    'oeuf', 'jaune d\'oeuf', 'blanc d\'oeuf', 'yaourt', 'fromage', 'fromage râpé', 'gruyère',
    'emmental', 'parmesan', 'mozzarella', 'comté', 'chèvre', 'feta', 'reblochon', 'ricotta',
    'mascarpone', 'fromage blanc', 'camembert', 'roquefort', 'cheddar', 'brie', 'raclette',
    'petit suisse', 'pâte brisée', 'pâte feuilletée', 'pâte sablée', 'pâte à pizza', 'oeuf entier',
    'milk', 'butter', 'cream', 'egg', 'yogurt', 'cheese', 'pie crust', 'puff pastry',
  ],
  'bakery': [
    'pain', 'baguette', 'brioche', 'pain de mie', 'pain complet', 'pain burger', 'tortilla', 'pita',
    'bread', 'bun', 'brioche bun',
  ],
  'pantry': [
    'pâtes', 'spaghetti', 'tagliatelle', 'penne', 'riz', 'semoule', 'lentille', 'pois chiche',
    'haricot rouge', 'haricot blanc', 'quinoa', 'boulgour', 'huile', 'huile d\'olive', 'vinaigre',
    'vinaigre balsamique', 'conserve', 'tomate concassée', 'coulis de tomate', 'concentré de tomate',
    'tomate pelée', 'sauce tomate', 'bouillon', 'cube de bouillon', 'fond de veau', 'sauce soja',
    'mayonnaise', 'ketchup', 'olive', 'cornichon', 'câpre', 'chapelure', 'lait de coco', 'nouille',
    'vermicelle', 'couscous', 'polenta', 'pâte à ravioli', 'feuille de brick', 'galette de riz',
    'rice', 'pasta', 'noodle', 'oil', 'olive oil', 'vinegar', 'stock', 'broth', 'lentil', 'chickpea',
    'bean', 'soy sauce', 'coconut milk', 'breadcrumb',
  ],
  'sweet': [
    'sucre', 'sucre glace', 'sucre roux', 'sucre vanillé', 'cassonade', 'farine', 'levure',
    'levure chimique', 'levure boulangère', 'chocolat', 'chocolat noir', 'pépite de chocolat', 'cacao',
    'miel', 'confiture', 'vanille', 'gousse de vanille', 'amande', 'poudre d\'amande', 'noisette',
    'noix', 'raisin sec', 'maïzena', 'fécule', 'gélatine', 'sirop', 'café', 'thé', 'biscuit',
    'caramel', 'compote', 'pâte à tartiner', 'flocon d\'avoine', 'pain d\'épices', 'praliné',
    'sugar', 'flour', 'baking powder', 'yeast', 'chocolate', 'cocoa', 'honey', 'jam', 'vanilla',
    'almond', 'hazelnut', 'walnut', 'cornstarch', 'coffee', 'tea', 'oat',
  ],
  'spices': [
    'sel', 'gros sel', 'fleur de sel', 'poivre', 'poivre blanc', 'poivre noir', 'muscade',
    'noix de muscade', 'cannelle', 'curry', 'paprika', 'cumin', 'piment', 'piment d\'espelette',
    'herbes de provence', 'laurier', 'feuille de laurier', 'clou de girofle', 'safran', 'curcuma',
    'origan', 'quatre épices', 'gingembre moulu', 'moutarde', 'moutarde à l\'ancienne', 'bouquet garni',
    'tabasco', 'sauce worcestershire', 'ras el hanout', 'colombo',
    'salt', 'pepper', 'black pepper', 'nutmeg', 'cinnamon', 'chili', 'bay leaf', 'oregano', 'turmeric',
    'mustard', 'clove',
  ],
  'frozen': [
    'surgelé', 'glace', 'sorbet', 'frozen', 'ice cream',
  ],
  'drinks': [
    'vin', 'vin blanc', 'vin rouge', 'vin blanc sec', 'bière', 'eau', 'eau gazeuse', 'jus', 'jus de citron',
    'jus d\'orange', 'cidre', 'rhum', 'cognac', 'porto', 'calvados', 'kirsch', 'champagne', 'soda',
    'limonade', 'whisky', 'vodka', 'liqueur', 'grand marnier', 'cointreau',
    'wine', 'beer', 'water', 'juice', 'rum', 'brandy', 'cider',
  ],
  'household': [
    'papier toilette', 'essuie-tout', 'lessive', 'liquide vaisselle', 'éponge', 'sac poubelle',
    'papier aluminium', 'film alimentaire', 'papier cuisson', 'savon', 'shampoing', 'dentifrice',
    'mouchoir', 'pastille lave-vaisselle',
    'toilet paper', 'paper towel', 'detergent', 'dish soap', 'sponge', 'trash bag', 'foil', 'soap',
  ],
};
