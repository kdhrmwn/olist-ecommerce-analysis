"""Export the dbt marts to CSV for Tableau Public (which cannot read DuckDB directly)."""
from pathlib import Path
import duckdb

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "olist.duckdb"
OUT = ROOT / "exports"
OUT.mkdir(exist_ok=True)

MARTS = ["fct_orders", "fct_order_items", "dim_customers", "dim_products", "dim_sellers"]

with duckdb.connect(str(DB), read_only=True) as con:
    for name in MARTS:
        path = OUT / f"{name}.csv"
        con.execute(f"COPY (SELECT * FROM analytics.{name}) TO '{path}' (HEADER, DELIMITER ',')")
        rows = con.execute(f"SELECT COUNT(*) FROM analytics.{name}").fetchone()[0]
        print(f"{name}: {rows:,} rows -> {path.relative_to(ROOT)}")