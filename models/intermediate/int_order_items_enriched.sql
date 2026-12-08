-- 1 ligne = 1 article dans une commande (même grain que stg_olist__order_items)
with items as (select * from {{ ref('stg_olist__order_items') }}),
products as (select * from {{ ref('stg_olist__products') }}),
translation as (select * from {{ ref('category_translation') }})

select
    items.*,
    coalesce(
        translation.product_category_name_english,
        products.product_category_name,
        'unknown'
    ) as category
from items
left join products using (product_id)
left join translation using (product_category_name)
