"""Export the dbt marts used by the Tableau dashboard to CSV (Tableau Public cannot read DuckDB).
Booleans are exported as 1/0 so Tableau reads them as numbers."""
from pathlib import Path
import duckdb

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "olist.duckdb"
OUT = ROOT / "exports"
OUT.mkdir(exist_ok=True)

MARTS = {
    "fct_orders": "* REPLACE (CAST(is_delivered AS INTEGER) AS is_delivered, CAST(is_late AS INTEGER) AS is_late)",
    "fct_order_items": "* REPLACE (CAST(is_delivered AS INTEGER) AS is_delivered)",
}

with duckdb.connect(str(DB), read_only=True) as con:
    for name, select in MARTS.items():
        path = OUT / f"{name}.csv"
        con.execute(f"COPY (SELECT {select} FROM analytics.{name}) TO '{path}' (HEADER, DELIMITER ',')")
        rows = con.execute(f"SELECT COUNT(*) FROM analytics.{name}").fetchone()[0]
        print(f"{name}: {rows:,} rows -> {path.relative_to(ROOT)}")
