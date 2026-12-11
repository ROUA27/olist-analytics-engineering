-- P2 · Paiements orphelins (1 % des paiements pointent vers une commande inconnue)
-- Le système de paiement a envoyé des lignes pour des commandes absentes de la base.
insert into raw.order_payments
select * replace ('orphelin_' || order_id as order_id)
from raw.order_payments
where hash(order_id || 'p2') % 100 = 0;
