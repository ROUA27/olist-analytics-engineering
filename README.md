# Analytics Engineering sur Olist : dépôt du cours

Projet fil rouge de la formation « Analytics Engineering » (4 jours) :
des CSV bruts d'une place de marché brésilienne jusqu'à des marts testés,
documentés, et branchés sur un outil de BI, avec dbt et DuckDB.

## Installation

```bash
python -m venv .venv
source .venv/bin/activate          # Windows : .venv\Scripts\activate
pip install -r requirements.txt
dbt --version
```

Versions testées : dbt-core 1.12.8, dbt-duckdb 1.11.1, DuckDB 2.0.1.

## Charger les données

1. Copier les 9 CSV d'Olist dans `data/` (voir `data/README.md`).
   Pour un test rapide, copier plutôt le contenu de `data_sample/` (2 000 commandes).
2. Depuis la racine du projet :

```bash
python scripts/load_raw.py
```

Le script crée `olist.duckdb` et y charge les tables brutes dans le schéma `raw`.

## Les branches

| Branche | État du projet | Pour |
|---|---|---|
| `jour2-debut` | Données chargées, exercices du jour 1, squelette dbt | Démarrer le jour 2 |
| `jour2-apres-midi` | Sources et 8 modèles staging | Rattraper après le TP 2a |
| `jour3-debut` | Seed, macro, modèles intermediate | Démarrer le jour 3 |
| `jour4-debut` | Tests, marts, contrat, snapshot, CI | Démarrer le jour 4 et le projet final |
| `main` | Tout, plus couche sémantique, exposure et export | Corrigé complet |

```bash
git switch jour3-debut     # repartir d'un point de reprise
```

## Commandes utiles

```bash
dbt debug                      # vérifier la connexion
dbt deps                       # installer dbt_utils (à partir de jour4-debut)
dbt seed                       # charger seeds/category_translation.csv
dbt build                      # seeds, modèles, tests, snapshots
dbt docs generate && dbt docs serve
```

`dbt deps` télécharge depuis hub.getdbt.com et github.com : vérifier que le réseau
de l'école les autorise.

## Ce qui échoue exprès sur les vraies données

Trois tests sont en `warn`, avec une explication dans le YAML :

- unicité de `review_id` (789 identifiants en double) ;
- `assert_payments_match_items` (249 commandes dont le paiement s'écarte de plus d'1 real) ;
- `items_amount` non nul dans `fct_orders` (775 commandes sans article).

## Données

Jeu de données « Brazilian E-Commerce Public Dataset by Olist », publié par Olist
sur Kaggle (olistbr/brazilian-ecommerce), licence CC BY-NC-SA 4.0 : usage non
commercial, attribution, partage dans les mêmes conditions. `data_sample/` en est
un extrait et suit la même licence.
