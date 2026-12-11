-- Une commande ne peut pas être livrée avant d'avoir été achetée.
-- 0 cas sur les vraies données ; corrigé du scénario p3 du kit de corruption.
select order_id, purchased_at, delivered_at
from {{ ref('stg_olist__orders') }}
where delivered_at < purchased_at
