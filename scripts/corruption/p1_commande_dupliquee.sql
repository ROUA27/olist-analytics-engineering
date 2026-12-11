-- P1 · Commandes en double (1 % des commandes chargées deux fois)
-- Comme après un chargement relancé à moitié : les mêmes lignes arrivent deux fois.
insert into raw.orders
select * from raw.orders
where hash(order_id || 'p1') % 100 = 0;
