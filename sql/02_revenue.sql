-- Q1: Monthly revenue, orders and month-over-month growth (delivered orders)
WITH monthly AS (
  SELECT date_trunc('month', o.order_purchase_timestamp) AS month,
         ROUND(SUM(oi.price), 2) AS revenue,
         COUNT(DISTINCT o.order_id) AS orders
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY 1
)
SELECT month, revenue, orders,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q2: Top 10 product categories by revenue and share of total
WITH cat AS (
  SELECT COALESCE(t.product_category_name_english, 'unknown') AS category,
         SUM(oi.price) AS revenue
  FROM order_items oi
  JOIN orders o ON o.order_id = oi.order_id
  JOIN products p ON p.product_id = oi.product_id
  LEFT JOIN product_category_name_translation t
         ON t.product_category_name = p.product_category_name
  WHERE o.order_status = 'delivered'
  GROUP BY 1
)
SELECT category,
       ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1) AS pct_of_total
FROM cat
ORDER BY revenue DESC
LIMIT 10;

-- Q3: Average order value by payment type
SELECT op.payment_type,
       COUNT(DISTINCT op.order_id) AS orders,
       ROUND(SUM(op.payment_value) / COUNT(DISTINCT op.order_id), 2) AS avg_order_value
FROM order_payments op
JOIN orders o ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY orders DESC;

-- Q4: Revenue by customer state, ranked
SELECT c.customer_state,
       ROUND(SUM(oi.price), 2) AS revenue,
       COUNT(DISTINCT o.order_id) AS orders,
       RANK() OVER (ORDER BY SUM(oi.price) DESC) AS revenue_rank
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY revenue DESC;