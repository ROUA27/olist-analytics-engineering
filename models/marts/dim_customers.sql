-- 1 ligne = 1 client unique (customer_unique_id, pas customer_id)
with customers as (
    select * from {{ ref('stg_olist__customers') }}
),
orders as (select * from {{ ref('stg_olist__orders') }})

select
    customers.customer_unique_id,
    -- 39 clients ont commandé depuis plusieurs États : any_value est un choix
    -- documenté, pas une vérité (alternative : l'État de la dernière commande)
    any_value(customers.state) as state,
    min(orders.purchased_at) as first_order_at,
    count(distinct orders.order_id) as nb_orders
from customers
join orders using (customer_id)
group by 1
