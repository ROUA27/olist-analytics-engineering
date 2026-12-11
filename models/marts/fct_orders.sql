-- 1 ligne = 1 commande. On agrège chaque table au grain de la commande
-- AVANT de la joindre : pas de fan-out.
with orders as (select * from {{ ref('int_orders_enriched') }}),
payments as (select * from {{ ref('int_order_payments_pivoted') }}),
items as (
    select
        order_id,
        count(*) as nb_items,
        sum(price) as items_amount,
        sum(freight_value) as freight_amount
    from {{ ref('stg_olist__order_items') }}
    group by 1
)

select
    orders.order_id,
    orders.customer_unique_id,
    orders.customer_state,
    orders.order_status,
    orders.purchased_at,
    orders.delivered_at,
    orders.estimated_delivery_at,
    orders.delivery_days,
    orders.is_late,
    items.nb_items,
    items.items_amount,
    items.freight_amount,
    payments.paid_total,
    payments.max_installments,
    -- Règle du CA livré, écrite une seule fois. La métrique, l'export et les
    -- requêtes la lisent sans la réécrire (docs/indicateurs/ca_livre.md).
    case
        when orders.order_status = 'delivered' then coalesce(items.items_amount, 0)
        else 0
    end as revenue_delivered
from orders
left join items using (order_id)
left join payments using (order_id)
