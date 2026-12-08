-- 1 ligne = 1 commande
with orders as (select * from {{ ref('stg_olist__orders') }}),
customers as (select * from {{ ref('stg_olist__customers') }})

select
    orders.*,
    customers.customer_unique_id,
    customers.state as customer_state,
    {{ days_between('purchased_at', 'delivered_at') }} as delivery_days,
    delivered_at > estimated_delivery_at as is_late
from orders
left join customers using (customer_id)
