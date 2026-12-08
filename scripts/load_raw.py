"""Charge les CSV d'Olist dans le schéma raw de olist.duckdb.

À lancer depuis la racine du projet :
    python scripts/load_raw.py
"""
import duckdb

con = duckdb.connect("olist.duckdb")
con.execute(open("scripts/load_raw.sql", encoding="utf-8").read())

for table in ["orders", "customers", "order_items", "order_payments",
              "order_reviews", "products", "sellers", "geolocation",
              "category_translation"]:
    n = con.execute(f"select count(*) from raw.{table}").fetchall()[0][0]
    print(f"raw.{table:<22} {n:>9} lignes")
