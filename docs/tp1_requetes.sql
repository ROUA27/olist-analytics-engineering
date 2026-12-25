-- TP1 Olist — Roua Cherni — SQL DuckDB, lecture seule.
-- Résultats issus des sorties enregistrées dans le notebook GitHub.
-- Les résultats volumineux sont résumés (effectif et exemples), sans identifiants individuels.

-- Connexion : contrôle initial
SELECT COUNT(*) AS nb_commandes FROM raw.orders;
-- Résultat : 99441.

-- 1. Inventaire
SELECT table_name FROM information_schema.tables WHERE table_schema = 'raw' ORDER BY table_name;
-- Résultat : category_translation, customers, geolocation, order_items, order_payments,
-- order_reviews, orders, products, sellers (9 tables).

SELECT COUNT(*) AS lignes, COUNT(DISTINCT order_id) AS cles_distinctes FROM raw.orders;
-- Résultat : 99441, 99441.

SELECT COUNT(*) AS lignes, COUNT(DISTINCT customer_id) AS cles_distinctes,
       COUNT(DISTINCT customer_unique_id) AS clients_uniques FROM raw.customers;
-- Résultat : 99441, 99441, 96096.

SELECT COUNT(*) AS lignes, COUNT(DISTINCT order_id) AS cles_distinctes FROM raw.order_items;
-- Résultat : 112650, 98666.
SELECT order_id, order_item_id, COUNT(*) AS n FROM raw.order_items
GROUP BY order_id, order_item_id HAVING COUNT(*) > 1;
-- Résultat : 0 ligne.
SELECT COUNT(*) AS nb_null FROM raw.order_items WHERE order_id IS NULL OR order_item_id IS NULL;
-- Résultat : 0.

SELECT COUNT(*) AS lignes, COUNT(DISTINCT order_id) AS cles_distinctes FROM raw.order_payments;
-- Résultat : 103886, 99440.
SELECT order_id, payment_sequential, COUNT(*) AS n FROM raw.order_payments
GROUP BY order_id, payment_sequential HAVING COUNT(*) > 1;
-- Résultat : 0 ligne.
SELECT COUNT(*) AS nb_null FROM raw.order_payments WHERE order_id IS NULL OR payment_sequential IS NULL;
-- Résultat : 0.

SELECT COUNT(*) AS lignes, COUNT(DISTINCT review_id) AS cles_distinctes,
       COUNT(*) - COUNT(DISTINCT review_id) AS ecart FROM raw.order_reviews;
-- Résultat : 99224, 98410, 814.
SELECT review_id, COUNT(*) AS n FROM raw.order_reviews GROUP BY review_id
HAVING COUNT(*) > 1 ORDER BY n DESC;
-- Résultat : 789 lignes, n = 2 ou 3.
SELECT review_id, order_id, COUNT(*) AS n FROM raw.order_reviews
GROUP BY review_id, order_id HAVING COUNT(*) > 1;
-- Résultat : 0 ligne.
SELECT COUNT(*) AS nb_null FROM raw.order_reviews WHERE review_id IS NULL OR order_id IS NULL;
-- Résultat : 0.

SELECT COUNT(*) AS lignes, COUNT(DISTINCT product_id) AS cles_distinctes FROM raw.products;
-- Résultat : 32951, 32951.
SELECT COUNT(*) AS lignes, COUNT(DISTINCT seller_id) AS cles_distinctes FROM raw.sellers;
-- Résultat : 3095, 3095.
SELECT COUNT(*) AS lignes, COUNT(DISTINCT product_category_name) AS cles_distinctes FROM raw.category_translation;
-- Résultat : 71, 71.
SELECT COUNT(*) AS lignes, COUNT(DISTINCT geolocation_zip_code_prefix) AS cles_distinctes FROM raw.geolocation;
-- Résultat : 1000163, 19015.
SELECT geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,
       geolocation_city, geolocation_state, COUNT(*) AS n
FROM raw.geolocation GROUP BY ALL HAVING COUNT(*) > 1 ORDER BY n DESC LIMIT 10;
-- Résultat : 10 groupes affichés ; maximum n=314 (Itapema, SC, 88220).

-- 2. Pièges
SELECT COUNT(*) AS nb_avis, COUNT(DISTINCT review_id) AS nb_id_distincts,
       COUNT(*) - COUNT(DISTINCT review_id) AS ecart FROM raw.order_reviews;
-- Résultat : 99224, 98410, 814.
SELECT COUNT(*) AS nb_identifiants_repetes FROM (
    SELECT review_id FROM raw.order_reviews GROUP BY review_id HAVING COUNT(*) > 1
);
-- Résultat : 789.
SELECT COUNT(*) AS nb_commandes_multipaiements FROM (
    SELECT order_id FROM raw.order_payments GROUP BY order_id HAVING COUNT(*) > 1
);
-- Résultat : 2961.
WITH montants AS (
    SELECT (SELECT SUM(price) FROM raw.order_items) AS ca_correct,
           (SELECT SUM(i.price) FROM raw.order_items i JOIN raw.order_payments p USING (order_id)) AS ca_fan_out
)
SELECT ROUND(ca_correct, 2) AS ca_correct, ROUND(ca_fan_out, 2) AS ca_fan_out,
       ROUND(ca_fan_out - ca_correct, 2) AS ecart_absolu,
       ROUND(100.0 * (ca_fan_out - ca_correct) / ca_correct, 2) AS ecart_pct FROM montants;
-- Résultat : 13591643.70, 14209115.34, 617471.64, 4.54.
-- Il s'agit des prix de tous les articles, et non du CA livré retenu ensuite.

SELECT COUNT(*) AS nb_commandes_livrees,
       COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS nb_dates_manquantes,
       ROUND(100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) / COUNT(*), 4) AS pct_dates_manquantes
FROM raw.orders WHERE order_status = 'delivered';
-- Résultat : 96478, 8, 0.0083.
SELECT order_id, order_status, order_purchase_timestamp, order_delivered_customer_date
FROM raw.orders WHERE order_status = 'delivered' AND order_delivered_customer_date IS NULL;
-- Résultat : 8 lignes, toutes delivered et date réelle NULL.
SELECT c.customer_state, COUNT(*) AS nb_livrees,
       COUNT(*) FILTER (WHERE o.order_delivered_customer_date IS NULL) AS nb_dates_manquantes,
       ROUND(100.0 * COUNT(*) FILTER (WHERE o.order_delivered_customer_date IS NULL) / COUNT(*), 4) AS pct_manquant
FROM raw.orders o JOIN raw.customers c USING (customer_id)
WHERE o.order_status = 'delivered' GROUP BY c.customer_state
HAVING nb_dates_manquantes > 0 ORDER BY pct_manquant DESC;
-- Résultat : RS 5345, 1, 0.0187 % ; SP 40501, 7, 0.0173 %.

-- 3. Questions métier
SELECT COUNT(*) AS nb_commandes_multicategories FROM (
    SELECT i.order_id FROM raw.order_items i JOIN raw.products p USING (product_id)
    GROUP BY i.order_id HAVING COUNT(DISTINCT p.product_category_name) > 1
);
-- Résultat : 727.
SELECT DATE_TRUNC('month', o.order_purchase_timestamp) AS mois,
       COALESCE(p.product_category_name, 'non_renseignee') AS categorie,
       ROUND(SUM(i.price), 2) AS chiffre_affaires
FROM raw.order_items i JOIN raw.orders o USING (order_id)
LEFT JOIN raw.products p USING (product_id) WHERE o.order_status = 'delivered'
GROUP BY mois, categorie ORDER BY mois, chiffre_affaires DESC;
-- Résultat : 1273 lignes. Exemples : 2016-09 beleza_saude 134.97 ;
-- 2016-10 moveis_decoracao 5690.52 ; 2018-08 dvds_blu_ray 8.90 (BRL).

SELECT COUNT(*) AS nb_lignes, COUNT(DISTINCT o.order_id) AS nb_commandes
FROM raw.orders o JOIN raw.customers c USING (customer_id);
-- Résultat : 99441, 99441.
SELECT c.customer_state AS etat, COUNT(*) AS nb_commandes,
       ROUND(AVG(DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 2) AS delai_moyen_jours
FROM raw.orders o JOIN raw.customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
AND o.order_purchase_timestamp IS NOT NULL GROUP BY c.customer_state ORDER BY delai_moyen_jours DESC;
-- Résultat : 27 États/DF. RR 41 commandes, 29.34 j ; AP 67, 27.18 j ; AM 145, 26.36 j ; SP 40494, 8.70 j.

SELECT COUNT(*) AS nb_commandes_multivendeurs FROM (
    SELECT order_id FROM raw.order_items GROUP BY order_id HAVING COUNT(DISTINCT seller_id) > 1
);
-- Résultat : 1278.
SELECT COUNT(*) AS nb_commandes_multiavis FROM (
    SELECT order_id FROM raw.order_reviews GROUP BY order_id HAVING COUNT(*) > 1
);
-- Résultat : 547.
WITH vendeurs_commandes AS (SELECT DISTINCT order_id, seller_id FROM raw.order_items)
SELECT v.seller_id, ROUND(AVG(r.review_score), 2) AS note_moyenne, COUNT(*) AS nb_avis
FROM raw.order_reviews r JOIN vendeurs_commandes v USING (order_id)
GROUP BY v.seller_id ORDER BY note_moyenne DESC;
-- Résultat : 3090 vendeurs avec avis attribué ; notes moyennes observées de 1 à 5.
WITH vendeurs_commandes AS (SELECT DISTINCT order_id, seller_id FROM raw.order_items)
SELECT r.review_id, r.order_id, v.seller_id, COUNT(*) AS n
FROM raw.order_reviews r JOIN vendeurs_commandes v USING (order_id)
GROUP BY 1, 2, 3 HAVING COUNT(*) > 1;
-- Résultat : 0 ligne.
WITH vendeurs_commandes AS (SELECT DISTINCT order_id, seller_id FROM raw.order_items)
SELECT COUNT(*) AS nb_null FROM raw.order_reviews r JOIN vendeurs_commandes v USING (order_id)
WHERE r.review_id IS NULL OR r.order_id IS NULL OR v.seller_id IS NULL;
-- Résultat : 0.
