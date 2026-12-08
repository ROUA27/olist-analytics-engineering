-- =====================================================================
-- Jour 1 · Exercices d'échauffement SQL sur Olist (DuckDB)
-- Résultats obtenus sur le jeu de données complet (99 441 commandes).
-- =====================================================================

-- Q1. Combien de commandes par statut ? Quelle part est livrée ?
select
    order_status,
    count(*) as n,
    round(100.0 * count(*) / sum(count(*)) over (), 1) as pct
from raw.orders
group by 1
order by n desc;
-- Résultat : delivered 96 478 (97,0 %), shipped 1 107, canceled 625,
-- unavailable 609, invoiced 314, processing 301, created 5, approved 2.


-- Q2. Délai moyen de livraison (en jours) par État du client.
select
    c.customer_state,
    round(avg(date_diff('day', o.order_purchase_timestamp,
                               o.order_delivered_customer_date)), 1) as delai_moyen
from raw.orders o
join raw.customers c using (customer_id)
where o.order_status = 'delivered'
  and o.order_delivered_customer_date is not null
group by 1
order by 2 desc;
-- Résultat : moyenne nationale 12,5 jours. Les plus lents : RR 29,3 ; AP 27,2 ;
-- AM 26,4. Le plus rapide : SP 8,7.
-- Attention : 8 commandes « delivered » n'ont pas de date de livraison.


-- Q3. Combien de clients uniques ont passé plus d'une commande ?
select count(*)
from (
    select c.customer_unique_id
    from raw.orders o
    join raw.customers c using (customer_id)
    group by 1
    having count(distinct o.order_id) > 1
);
-- Résultat : 2 997 clients sur 96 096 (3,1 %).
-- Avec customer_id, on trouverait 0 : chaque commande a son propre customer_id.


-- Q4 (bonus). Pour combien de commandes le total payé diffère-t-il
-- de la somme articles + frais de port ?
with i as (
    select order_id, sum(price + freight_value) as total
    from raw.order_items
    group by 1
),
p as (
    select order_id, sum(payment_value) as paye
    from raw.order_payments
    group by 1
)
select count(*)
from i
join p using (order_id)
where abs(i.total - p.paye) > 0.01;
-- Résultat : 380 commandes (249 avec un écart de plus d'1 real).
-- Sur ces 249, 236 sont payées en plusieurs fois et, dans 232 cas, le client
-- a payé plus que le total : piste des frais de paiement échelonné, à confirmer
-- avec le métier.


-- Démonstration du fan-out (slide « Le piège du fan-out »)
select
    (select round(sum(price), 0) from raw.order_items) as total_correct,
    (select round(sum(i.price), 0)
     from raw.orders o
     join raw.order_items i using (order_id)
     join raw.order_payments p using (order_id)) as total_avec_fan_out;
-- Résultat : 13 591 644 contre 14 209 115 BRL, soit environ 617 000 BRL
-- (+4,5 %) de chiffre d'affaires fantôme créé par la jointure.
