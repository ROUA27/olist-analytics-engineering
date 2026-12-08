-- Écrit fct_orders dans exports/fct_orders.csv à chaque build,
-- pour l'importer dans un outil de BI (matérialisation propre à dbt-duckdb).
{{ config(materialized='external',
          location='exports/fct_orders.csv',
          format='csv') }}
select * from {{ ref('fct_orders') }}
