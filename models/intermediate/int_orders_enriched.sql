-- 1 ligne = 1 commande
with orders as (select * from {{ ref('stg_olist__orders') }}),
customers as (select * from {{ ref('stg_olist__customers') }})

select
    orders.*,
    customers.customer_unique_id,
    customers.state as customer_state,
    {{ days_between('purchased_at', 'delivered_at') }} as delivery_days,
    -- Comparer des dates, pas des horodatages : la date promise est stockée à
    -- minuit, une livraison le jour promis n'est pas en retard (test unitaire
    -- livree_le_jour_promis). Avec la règle naïve : 7 826 retards ; corrigée : 6 534.
    cast(delivered_at as date) > cast(estimated_delivery_at as date) as is_late
from orders
left join customers using (customer_id)
