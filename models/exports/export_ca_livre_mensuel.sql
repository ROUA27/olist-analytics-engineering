-- CA livré par mois, lu par le tableau de bord. L'export additionne la colonne
-- revenue_delivered : il ne réécrit pas la règle.
{{ config(materialized='external',
          location='exports/ca_livre_mensuel.csv',
          format='csv') }}
select
    cast(date_trunc('month', purchased_at) as date) as mois,
    sum(revenue_delivered) as ca_livre
from {{ ref('fct_orders') }}
group by 1
order by 1
