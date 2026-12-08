-- Renvoie les commandes dont le total payé s'écarte de plus d'1 real
-- du total articles + frais de port.
-- Sur les vraies données : 249 commandes, dont 236 payées en plusieurs fois
-- et 232 où le client a payé plus que le total (piste : frais de paiement
-- échelonné). Gardé en avertissement le temps de confirmer avec le métier.
{{ config(severity='warn', store_failures=true) }}

with items as (
    select order_id, sum(price + freight_value) as total_items
    from {{ ref('stg_olist__order_items') }}
    group by 1
),

payments as (
    select order_id, sum(payment_value) as total_paid
    from {{ ref('stg_olist__order_payments') }}
    group by 1
)

select *
from items
join payments using (order_id)
where abs(total_items - total_paid) > 1
