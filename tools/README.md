# Wine pairing data

`build_wine_pairing_model.py` builds the two files of `assets/wine_pairing/` used by
`lib/utilities/wine_pairing.dart`:

- `model.json`: for each grape and wine type, the share of wines recommended with each
  food category (beef, poultry, rich fish, soft cheese…).
- `ingredients.json`: ingredient names → food category.

```
python3 -I tools/build_wine_pairing_model.py
```

Inputs, in `tools/data/` (not committed):

- `XWines_Full_100K_wines.csv` — X-Wines dataset, to download from
  https://github.com/rogerioxavier/X-Wines
- `off_ingredients.json` — Open Food Facts ingredients taxonomy, downloaded by the script if missing.

## Licenses and attribution

- **X-Wines** — CC0 1.0. de Azambuja, R. X.; Morais, A. J.; Filipe, V. *X-Wines: A Wine
  Dataset for Recommender Systems and Machine Learning*. Big Data and Cognitive Computing,
  2023, 7(1), 20. https://doi.org/10.3390/bdcc7010020
- **Open Food Facts** — the ingredient names of `ingredients.json` not in the script's
  curated lists come from the Open Food Facts ingredients taxonomy, under the Open Database
  License (ODbL 1.0, https://opendatacommons.org/licenses/odbl/1-0/).
  `ingredients.json` is a derived database and stays under ODbL.

Both are credited in the app (Settings → Credits).
