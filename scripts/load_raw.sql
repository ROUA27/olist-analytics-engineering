-- Simule l'étape « Extract-Load » : charge les CSV bruts, sans aucune transformation.
-- À lancer depuis la racine du projet : python scripts/load_raw.py
create schema if not exists raw;

create or replace table raw.orders as
select * from read_csv_auto('data/olist_orders_dataset.csv');

create or replace table raw.customers as
select * from read_csv_auto('data/olist_customers_dataset.csv');

create or replace table raw.order_items as
select * from read_csv_auto('data/olist_order_items_dataset.csv');

create or replace table raw.order_payments as
select * from read_csv_auto('data/olist_order_payments_dataset.csv');

create or replace table raw.order_reviews as
select * from read_csv_auto('data/olist_order_reviews_dataset.csv');

create or replace table raw.products as
select * from read_csv_auto('data/olist_products_dataset.csv');

create or replace table raw.sellers as
select * from read_csv_auto('data/olist_sellers_dataset.csv');

create or replace table raw.geolocation as
select * from read_csv_auto('data/olist_geolocation_dataset.csv');

create or replace table raw.category_translation as
select * from read_csv_auto('data/product_category_name_translation.csv');
