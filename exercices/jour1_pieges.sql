-- =====================================================================
-- Jour 1 · Les 7 pièges d'Olist, vérifiés par une requête
-- Résultats obtenus sur le jeu de données complet.
-- =====================================================================

-- 1. customer_id change à chaque commande
select count(*) as lignes,
       count(distinct customer_id) as customer_id_distincts,
       count(distinct customer_unique_id) as clients_uniques
from raw.customers;
-- 99 441 / 99 441 / 96 096

-- 2. Plusieurs paiements par commande
select count(*) from (
    select order_id from raw.order_payments group by 1 having count(*) > 1
);
-- 2 961 commandes ont plusieurs lignes de paiement

-- 3. review_id n'est pas unique
select count(*) as lignes, count(distinct review_id) as review_id_distincts
from raw.order_reviews;
-- 99 224 lignes pour 98 410 review_id : 789 identifiants apparaissent plusieurs fois.
-- La paire (review_id, order_id), elle, est unique.
-- Par ailleurs : 547 commandes ont plusieurs avis, 768 n'en ont aucun.

-- 4. Fautes dans les noms de colonnes
describe raw.products;
-- product_name_lenght, product_description_lenght

-- 5. Catégories en portugais, parfois vides
select count(*) from raw.products where product_category_name is null;
-- 610 produits sans catégorie
select distinct p.product_category_name
from raw.products p
left join raw.category_translation t using (product_category_name)
where p.product_category_name is not null
  and t.product_category_name is null;
-- 2 catégories absentes de la traduction : pc_gamer,
-- portateis_cozinha_e_preparadores_de_alimentos

-- 6. Plusieurs lignes par code postal dans geolocation
select count(*) as lignes,
       count(distinct geolocation_zip_code_prefix) as codes_postaux
from raw.geolocation;
-- 1 000 163 lignes pour 19 015 codes postaux (jusqu'à 1 146 lignes pour un même code).
-- 157 codes postaux de clients n'existent pas dans geolocation.

-- 7. Commandes annulées ou pas encore livrées
select order_status, count(*) as n,
       count(order_delivered_customer_date) as avec_date_livraison
from raw.orders
group by 1
order by n desc;
-- 2 963 commandes ne sont pas « delivered ».
-- 8 commandes « delivered » n'ont pas de date de livraison ;
-- 6 commandes non « delivered » en ont une.
-- Bonus : 775 commandes n'ont aucun article (presque toutes annulées ou indisponibles).
