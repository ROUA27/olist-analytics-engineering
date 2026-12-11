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

Versions testées : dbt-core 1.12.8, dbt-duckdb 1.11.1, DuckDB 2.0.1, dbt-metricflow 0.16.0.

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
| `jour3-debut` | Seed, macro, modèles intermediate, kit de corruption | Démarrer le jour 3 |
| `jour4-debut` | Tests (dont réconciliation), marts, contrat, snapshot, CI, outils du projet final | Démarrer le jour 4 et le projet final |
| `main` | Tout, plus l'indicateur `ca_livre` de bout en bout : métrique, export, exposure, fiche | Corrigé complet |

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

## Vérifier un indicateur

Les trois critères d'évaluation du module, chacun avec sa commande :

| Critère | Commande |
|---|---|
| La généalogie de chaque indicateur est traçable | `dbt ls -s +exposure:<nom>` et la fiche `docs/indicateurs/<nom>.md` |
| Les tests détectent une incohérence | `python scripts/verifier_detection.py` (kit de corruption) |
| Un indicateur donne la même valeur partout | `python scripts/verifier_coherence.py` (SQL, `mf query`, export) |

Consignes du projet final et liste des indicateurs : `docs/indicateurs/README.md`.
Exemple complet : `docs/indicateurs/ca_livre.md` et `indicateurs/ca_livre.yml`.

## Ce qui échoue exprès sur les vraies données

Trois tests sont en `warn`, avec une explication dans le YAML :

- unicité de `review_id` (789 identifiants en double) ;
- `assert_payments_match_items` (249 commandes dont le paiement s'écarte de plus d'1 real) ;
- `items_amount` non nul dans `fct_orders` (775 commandes sans article).

Et un bug volontairement présent dans `jour3-debut` : la règle de retard
`delivered_at > estimated_delivery_at` compare des horodatages alors que la date
promise est stockée à minuit. 1 292 commandes livrées le jour promis sont marquées
en retard à tort (7 826 retards au lieu de 6 534). Le test unitaire
`livree_le_jour_promis` le révèle ; la correction est dans `jour4-debut`.

## Résultats de référence (jeu complet)

| Table | Lignes |
|---|---|
| fct_orders | 99 441 |
| fct_order_items | 112 650 |
| dim_customers | 96 096 |
| dim_products | 32 951 |
| dim_sellers | 3 095 |
| dim_dates | 1 096 |

Les corrigés des exercices du jour 1, avec leurs résultats, sont dans `exercices/`.

## Données

Jeu de données « Brazilian E-Commerce Public Dataset by Olist », publié par Olist
sur Kaggle (olistbr/brazilian-ecommerce), licence CC BY-NC-SA 4.0 : usage non
commercial, attribution, partage dans les mêmes conditions. `data_sample/` en est
un extrait et suit la même licence.
