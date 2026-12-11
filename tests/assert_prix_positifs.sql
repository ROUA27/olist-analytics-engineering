-- Un prix ou un frais de port négatif fausse tous les montants (0 cas réel).
-- Protège ca_livre : voir docs/indicateurs/ca_livre.md.
select order_id, order_item_id, price, freight_value
from {{ ref('stg_olist__order_items') }}
where price < 0 or freight_value < 0
