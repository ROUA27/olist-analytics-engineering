-- 1 ligne = 1 produit
with products as (select * from {{ ref('stg_olist__products') }}),
translation as (select * from {{ ref('category_translation') }})

select
    products.product_id,
    coalesce(
        translation.product_category_name_english,
        products.product_category_name,
        'unknown'
    ) as category,
    products.weight_g,
    products.length_cm,
    products.height_cm,
    products.width_cm,
    products.photos_qty
from products
left join translation using (product_category_name)
