-- Réconciliation entre couches : dim_customers contient exactement les clients
-- uniques du staging (96 096 sur les vraies données).
with staging as (
    select count(distinct customer_unique_id) as nb from {{ ref('stg_olist__customers') }}
),
mart as (select count(*) as nb from {{ ref('dim_customers') }})

select staging.nb as nb_staging, mart.nb as nb_mart
from staging, mart
where staging.nb != mart.nb
