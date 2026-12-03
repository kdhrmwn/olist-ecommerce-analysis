-- Q5: Average actual vs estimated delivery time by month
SELECT date_trunc('month', order_purchase_timestamp) AS month,
       COUNT(*) AS orders,
       ROUND(AVG(delivery_days), 1) AS avg_actual_days,
       ROUND(AVG(estimated_days), 1) AS avg_estimated_days
FROM delivered_orders
GROUP BY 1
ORDER BY 1;

-- Q6: Late delivery rate by customer state
SELECT c.customer_state,
       COUNT(*) AS orders,
       ROUND(100.0 * AVG(d.is_late::INT), 1) AS pct_late,
       ROUND(AVG(d.delivery_days), 1) AS avg_delivery_days
FROM delivered_orders d
JOIN customers c ON c.customer_id = d.customer_id
GROUP BY 1
HAVING COUNT(*) >= 100
ORDER BY pct_late DESC;

-- Q7: Late delivery rate by product category (min 200 orders)
SELECT COALESCE(t.product_category_name_english, 'unknown') AS category,
       COUNT(DISTINCT d.order_id) AS orders,
       ROUND(100.0 * AVG(d.is_late::INT), 1) AS pct_late
FROM delivered_orders d
JOIN order_items oi ON oi.order_id = d.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
GROUP BY 1
HAVING COUNT(DISTINCT d.order_id) >= 200
ORDER BY pct_late DESC
LIMIT 15;

-- Q8: Average review score for late vs on-time orders
-- (one review per order: the most recent one)
WITH latest_review AS (
  SELECT order_id, review_score
  FROM (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (PARTITION BY order_id
                              ORDER BY review_creation_date DESC) AS rn
    FROM order_reviews
  )
  WHERE rn = 1
)
SELECT CASE WHEN d.is_late THEN 'late' ELSE 'on time' END AS delivery_status,
       COUNT(*) AS orders,
       ROUND(AVG(r.review_score), 2) AS avg_review_score,
       ROUND(100.0 * AVG((r.review_score <= 2)::INT), 1) AS pct_bad_reviews
FROM delivered_orders d
JOIN latest_review r ON r.order_id = d.order_id
GROUP BY 1;