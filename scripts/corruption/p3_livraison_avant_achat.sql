-- P3 · Livrées avant d'être achetées (2 % des commandes livrées)
-- Une erreur de fuseau ou de saisie place la livraison deux jours avant l'achat.
-- Aucun test du jour 2 ne l'attrape : à vous d'en écrire un.
update raw.orders
set order_delivered_customer_date = order_purchase_timestamp - interval 2 day
where order_status = 'delivered'
  and hash(order_id || 'p3') % 50 = 0;
