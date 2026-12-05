# Olist E-Commerce Analysis: Late Delivery and Customer Satisfaction

An end-to-end analytics project on the public Olist Brazilian e-commerce dataset (about 100k orders, 2016 to 2018). Raw CSVs are loaded into DuckDB, modelled and tested with dbt, analysed in SQL and Python, and presented in a Tableau Public dashboard.

**Business question:** how much does late delivery hurt customer satisfaction, and where should Olist act first?

## Dashboard
![Dashboard](images/dashboard.png)

[Public Tableau Link](https://public.tableau.com/views/OlistEcommerceDeliveryDashboard/Dashboard2?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

## Key findings

- **Late delivery wrecks reviews.** Late orders average 2.57 stars against 4.29 for on-time orders (a gap of about 1.7 points). 54.1% of late orders get a 1 or 2 star review, against 9.2% of on-time orders, roughly 6 times as likely. Delivery days and review score are negatively correlated (Spearman -0.52).
- **Lateness is a regional problem.** The share of late orders ranges from 2.9% in RO to 23.9% in AL. AL, MA and PI are the worst states (states with fewer than 100 delivered orders are excluded).
- **Estimates are conservative on average, but not reliable.** Average delivery took 12.5 days against 24.4 days estimated, yet 8.1% of orders still arrived late.
- **Late peaks do not line up with revenue peaks.** Revenue grew about 8x over the period and peaked in Nov 2017 (R$987,765, 14.3% late). The late-delivery rate peaked in Mar 2018 at 21.4%, after the Black Friday volume and carrier backlog.
- **Revenue is concentrated.** SP generates about 38% of revenue and the top 3 states about 63%. health_beauty is the top category at 9.3%, and the top 10 categories make up 62.4%.

## Recommendations

1. Fix delivery performance in AL, MA and PI first, where late rates are highest and reviews suffer most.
2. Add buffer to delivery estimates for high-risk states and for peak periods (November to March).
3. Alert sellers and carriers when an order is at risk of lateness, rather than waiting for the bad review.
4. Monitor the monthly late rate, not only revenue, since the two peak in different months.

## How the project is built

```
raw CSVs  ->  DuckDB  ->  dbt staging  ->  dbt marts  ->  CSV exports  ->  Tableau Public
                          (cleaning)     (fct_orders,
                                          fct_order_items)
```

![dbt lineage](images/dbt_lineage.png)

- **Staging models** rename, cast and clean each raw table.
- **Marts:** `fct_orders` (one row per order) and `fct_order_items` (one row per item), where late flags, delivery days and revenue are defined once.
- **Tests:** 62 pass and 1 intentional warning (`dbt build`). They cover unique and not-null keys, relationships, accepted values and three custom SQL tests (`olist_dbt/tests/`).
- **Tableau:** the two exports are never joined, which avoids fan-out and double counting.

### Definitions

| Metric | Definition |
|---|---|
| Revenue | Sum of item price on delivered orders only (excludes freight and payment fees) |
| Late | Delivered after the estimated delivery date |
| Delivered orders | 96,478 in the marts |
| Review score | Mean of review scores; one review per order is used (see below) |

### Data-quality findings

Documented with queries in `notebooks/06_dbt_validation.ipynb`:

- **`review_id` is not unique.** The same id appears on several orders, so the marts key reviews by order, not by review id.
- **246 delivered orders have payments that differ from items + freight.** 233 of them are credit card orders paid in 2 or more instalments (0.47% of those orders, against 0.02% for single-payment card orders), which fits instalment fees or interest. The data has no fee column, so the cause cannot be confirmed. Revenue therefore uses item prices, and the test is kept as a warning.
- **8 delivered orders have no delivery date.** They are in the marts but cannot be classed as late or on time.
- **Version 1 (notebook queries) and version 2 (dbt) reconcile:** 96,470 vs 96,478 delivered orders, the 8-order difference being the orders above.

## Repository structure

```
├── data/
│   ├── raw/            # Olist CSVs (not tracked, download from Kaggle)
│   └── exports/        # earlier exploratory exports
├── notebooks/          # 01-05 exploration and analysis, 06 dbt validation
├── sql/                # standalone analysis queries
├── olist_dbt/          # dbt project: staging, marts, tests
├── src/export_marts.py # exports the marts to CSV for Tableau
├── images/             # dashboard and lineage screenshots
└── requirements.txt
```

## How to run

```bash
git clone https://github.com/<your-username>/olist-ecommerce-analysis.git
cd olist-ecommerce-analysis
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

1. Download the [Olist dataset from Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and put the CSVs in `data/raw/`.
2. Load them into DuckDB (`data/olist.duckdb`) using notebook `01`.
3. Build and test the models:
   ```bash
   cd olist_dbt
   dbt build --profiles-dir .
   ```
4. Export the marts for Tableau: `python src/export_marts.py` (writes to `exports/`).
5. Open `notebooks/06_dbt_validation.ipynb` to reproduce the validation checks.

## Limitations

- Observational data: late delivery is associated with low reviews, not proven to cause them.
- Late status is measured against Olist's own estimate, and 8 delivered orders have no delivery date.
- Only delivered orders count towards revenue and late rates, and states with fewer than 100 delivered orders are excluded from state comparisons.
- Revenue excludes freight and payment fees, and the instalment mismatch cannot be explained fully from the data.

## Tools

DuckDB, dbt (dbt-duckdb), SQL, Python (pandas, scipy, matplotlib), Jupyter, Tableau Public.

## Data source

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle (CC BY-NC-SA 4.0).
