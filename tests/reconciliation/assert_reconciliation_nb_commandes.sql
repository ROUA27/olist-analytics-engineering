-- Réconciliation entre couches : le mart compte autant de commandes que le staging.
-- Un écart trahit une jointure qui duplique (fan-out) ou qui perd des lignes.
with staging as (select count(*) as nb from {{ ref('stg_olist__orders') }}),
mart as (select count(*) as nb from {{ ref('fct_orders') }})

select staging.nb as nb_staging, mart.nb as nb_mart
from staging, mart
where staging.nb != mart.nb
