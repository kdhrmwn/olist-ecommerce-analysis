# Olist E-commerce Analysis: Revenue and Delivery Performance

Analysis of about 100k Brazilian e-commerce orders (2016 to 2018) using SQL (DuckDB), Python and Tableau. It finds what drives late deliveries and low review scores, and where revenue comes from.

**Live dashboard:** [[Tableau Public link]
](https://public.tableau.com/views/olist-ecommerce-delivery-dashboard/Dashboard?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

**Dashboard**
<img width="2398" height="2198" alt="dashboard_overview" src="https://github.com/user-attachments/assets/b87f76c8-a841-4310-aacc-06c1d15e2805" />

## Business question
What drives late deliveries and low customer reviews, and which product categories and regions generate the most revenue?

## Dataset
[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle): 9 related tables covering orders, items, payments, reviews, customers, sellers, products and geolocation, from Sep 2016 to Oct 2018.

## Key findings
- **Late delivery hurts reviews.** Late orders score 1.73 points lower (2.57 vs 4.29; 95% CI -1.77 to -1.69; Cohen's d = -1.45; Mann-Whitney p < 0.001).
- **Late orders are about 6x as likely to get a bad review:** 54.1% get 1 or 2 stars, against 9.2% of on-time orders.
- **Longer delays, lower scores.** Among late orders, the correlation between days late and review score is -0.52 (Spearman).
- **Geography matters most.** Late rates range from 2.9% (RO) to 23.9% (AL). The worst states are in the north-east (AL, MA, PI), against 5.9% in SP and 5.6% in MG. Product category matters much less (about 8% to 13% across the larger categories).
- **Estimates are conservative.** Orders take about 12.5 days on average against 24.4 days estimated, and 8.1% arrive late.
- **Revenue grew about 8x** from Jan 2017 to Jan 2018, peaking in Nov 2017 (R$987,765), then levelled off. The late rate peaked in Nov 2017 (14.3%), Feb 2018 (16.0%) and Mar 2018 (21.4%).
- **Revenue is concentrated.** SP generates about 38% of revenue and the top three states about 63%. health_beauty is the top category (9.3%), and the top 10 categories make up 62.4%.

## Recommendations
- Prioritise logistics improvements in the highest-late-rate states.
- Set delivery estimates more accurately for slow regions, because late is measured against the promise made to the customer.
- Monitor the late rate monthly, with alerts during demand peaks.

## Approach
1. **Load and check data:** 9 CSVs into DuckDB, with checks for types, nulls, duplicates and date ranges.
2. **Clean:** delivered orders only for delivery analysis, "late" defined as arriving after the estimated date, one review per order (the most recent).
3. **SQL analysis:** revenue, delivery performance and reviews using joins, CTEs and window functions.
4. **Statistics:** Mann-Whitney U test, difference in means with confidence interval, effect sizes, chi-square test and Spearman correlation.
5. **Dashboard:** Tableau Public dashboard built from exported summary tables.

## Repository structure
```
├── data/exports/     summary CSVs used by the dashboard (raw data not included)
├── sql/              SQL queries (revenue, delivery)
├── notebooks/        cleaning, SQL runners, hypothesis tests, exports
├── dashboard/        dashboard screenshot
├── reports/          findings report
└── requirements.txt
```

## How to run
1. Download the dataset from Kaggle and put the CSVs in `data/raw/`.
2. Create a virtual environment and run `pip install -r requirements.txt`.
3. Run the notebooks in numeric order.

## Limitations
- The review analysis shows association, not causation. Late orders may differ in region, seller or product.
- Reviews are voluntary, so unhappy customers may be over-represented. The review analysis uses the 95,824 delivered orders that have a review (of 96,470 delivered).
- "Late" is measured against Olist's own estimate.
- Revenue is item price only (freight excluded) from delivered orders. Order volumes in 2016 and the final months of 2018 are very low.

## Tools
Python (pandas, SciPy, matplotlib), SQL (DuckDB), Jupyter, Tableau Public, Git.
