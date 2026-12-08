-- 1 ligne = 1 article dans une commande
with items as (select * from {{ ref('int_order_items_enriched') }}),
orders as (select * from {{ ref('int_orders_enriched') }})

select
    {{ dbt_utils.generate_surrogate_key(['items.order_id', 'items.order_item_id']) }} as order_item_key,
    items.order_id,
    items.order_item_id,
    items.product_id,
    items.seller_id,
    orders.customer_unique_id,
    orders.order_status,
    orders.purchased_at,
    cast(orders.purchased_at as date) as purchase_date,
    items.category,
    items.price,
    items.freight_value
from items
left join orders using (order_id)
