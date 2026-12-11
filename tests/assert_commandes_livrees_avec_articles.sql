-- Une commande livrée a au moins un article. Sur les vraies données : 0 cas
-- (les 775 commandes sans article ne sont pas livrées). Une commande livrée
-- sans article compterait pour 0 dans le CA livré sans que rien ne le signale.
select order_id, order_status
from {{ ref('fct_orders') }}
where order_status = 'delivered' and nb_items is null
