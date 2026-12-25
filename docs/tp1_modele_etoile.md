# TP 1 · Modèle en étoile d'Olist

Étudiante : Roua Cherni (travail individuel)

Consignes : `docs/tp1_consignes.md`. Requêtes : `docs/tp1_requetes.sql`.

## 1. Inventaire des tables brutes

| Table | Lignes | Clé candidate | Unique ? |
|---|---:|---|---|
| orders | 99 441 | `order_id` | Oui |
| customers | 99 441 | `customer_id` | Oui |
| order_items | 112 650 | (`order_id`, `order_item_id`) | Oui |
| order_payments | 103 886 | (`order_id`, `payment_sequential`) | Oui |
| order_reviews | 99 224 | (`review_id`, `order_id`) | Oui |
| products | 32 951 | `product_id` | Oui |
| sellers | 3 095 | `seller_id` | Oui |
| category_translation | 71 | `product_category_name` | Oui |
| geolocation | 1 000 163 | Aucune clé naturelle dans les colonnes disponibles | Non |

Les clés simples ont autant de valeurs distinctes non nulles que de lignes. Les clés composées ne présentent ni doublon ni valeur nulle. Dans `geolocation`, 19 015 préfixes distincts et des lignes entièrement identiques empêchent de retenir une clé naturelle. `customer_unique_id` identifie 96 096 clients distincts, contrairement à `customer_id`.

## 2. Pièges vérifiés

| Piège | Résultat de la requête | Conséquence pour le modèle |
|---|---|---|
| Non-unicité de `review_id` | 99 224 lignes, 98 410 identifiants distincts ; 789 identifiants répétés, 814 occurrences excédentaires | Retenir (`review_id`, `order_id`) pour identifier un avis source |
| Fan-out articles/paiements | 2 961 commandes à plusieurs paiements ; somme des prix avant jointure : 13 591 643,70 BRL ; après : 14 209 115,34 BRL ; écart net +617 471,64 BRL (+4,54 %) | Conserver le prix au grain article ; agréger les faits au grain commun avant toute combinaison nécessaire |
| Dates de livraison manquantes | 8 sur 96 478 commandes livrées (0,0083 %), dont 7 en SP et 1 en RS | Conserver les commandes, laisser le délai NULL et exclure ces lignes de la moyenne |

## 3. Des questions métier au grain

| Question | Mesure | Grain du fait : 1 ligne = | Dimensions |
|---|---|---|---|
| Chiffre d'affaires par catégorie et par mois | SUM(price) des commandes livrées, hors port (BRL) | Un article commandé | Produit (catégorie), date (mois d'achat) |
| Délai de livraison par État | AVG(delivery_delay_days), en jours calendaires | Une commande | Client (État) |
| Note moyenne par vendeur | AVG(review_score), sur 5 | Un avis source associé à un vendeur distinct de la commande | Vendeur |

Vérifications : 727 commandes multicatégories ; jointure commandes/clients : 99 441 lignes et autant de commandes distinctes ; 1 278 commandes multivendeurs et 547 commandes multiavis. La clé du fait avis-vendeur a été vérifiée sur la jointure dédupliquée : aucun doublon ni NULL.

## 4. Tables de faits et dimensions

| Table | Type (fait / dimension) | Grain : 1 ligne = | Clé |
|---|---|---|---|
| dim_sellers | dimension | Un vendeur | `seller_id` |
| dim_products | dimension | Un produit | `product_id` |
| dim_customers | dimension | Un profil client associé à une commande | `customer_id` |
| dim_dates | dimension | Un jour | `date_day` (calendrier à générer) |
| fct_order_items | fait | Un article commandé | (`order_id`, `order_item_id`) |
| fct_orders | fait | Une commande | `order_id` |
| fct_reviews_sellers | fait | Un avis source associé à un vendeur | (`review_id`, `order_id`, `seller_id`) |

## 5. Choix de modélisation

- CA : somme des prix des articles des commandes livrées, hors frais de livraison, par mois d'achat. Le statut reste disponible dans le fait ; les 727 commandes multicatégories justifient le grain article.
- Produit : intégrer la traduction anglaise dans la dimension produit ; conserver la catégorie originale et un libellé explicite pour les catégories absentes. Une jointure gauche préserve les articles sans correspondance.
- Délai : conserver toutes les commandes et calculer le délai uniquement si le statut est `delivered` et les deux dates sont disponibles. Les huit dates manquantes ne sont pas imputées ; leur cause est inconnue.
- Avis : attribuer chaque avis à chaque vendeur distinct de sa commande via `SELECT DISTINCT order_id, seller_id`. Cette règle évite une pondération par nombre d'articles ; la note reste celle de la commande globale, pas une note individuelle du vendeur. Les avis sans vendeur identifiable sont exclus de cet indicateur.
- Dimensions communes : partager `dim_dates` (achat pour ventes et commandes, création pour avis) et `dim_sellers` (ventes et avis). Les relations cibles sont de type 1 vers 0..N, sans liaison directe entre faits.
- Sources non retenues : `order_payments` n'est pas nécessaire au CA fondé sur les prix ; `geolocation` n'est pas nécessaire à l'analyse par État, déjà disponible dans `customers`.
- Validation : les clés sources et la clé avis-vendeur ont été contrôlées dans le notebook. Le calendrier et l'intégrité référentielle de toutes les relations cibles restent à tester lors de l'implémentation physique.

## 6. Schéma

![Schéma en étoile](tp1_schema.png)
