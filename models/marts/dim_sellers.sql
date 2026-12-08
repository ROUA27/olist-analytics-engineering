-- 1 ligne = 1 vendeur
with sellers as (select * from {{ ref('stg_olist__sellers') }}),
geo as (select * from {{ ref('int_geolocation_dedup') }})

select
    sellers.seller_id,
    sellers.city,
    sellers.state,
    sellers.zip_code_prefix,
    geo.lat,
    geo.lng
from sellers
left join geo using (zip_code_prefix)
