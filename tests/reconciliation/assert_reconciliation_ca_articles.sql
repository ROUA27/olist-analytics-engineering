-- Réconciliation entre couches : le montant des articles est le même au staging,
-- dans fct_order_items (grain article) et dans fct_orders (grain commande),
-- à un centime près. Sur les vraies données : 13 591 643,70 BRL partout.
with staging as (
    select sum(price) as montant from {{ ref('stg_olist__order_items') }}
),
grain_article as (
    select sum(price) as montant from {{ ref('fct_order_items') }}
),
grain_commande as (
    select sum(items_amount) as montant from {{ ref('fct_orders') }}
)

select
    staging.montant as staging,
    grain_article.montant as fct_order_items,
    grain_commande.montant as fct_orders
from staging, grain_article, grain_commande
where abs(staging.montant - grain_article.montant) > 0.01
   or abs(staging.montant - grain_commande.montant) > 0.01
