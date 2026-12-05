{{ config(severity='warn') }}
-- Delivered orders where payments differ from items + freight by more than 1.
select order_id, items_revenue, freight_total, payment_total
from {{ ref('fct_orders') }}
where is_delivered
  and item_count > 0
  and payment_total is not null
  and abs(payment_total - (items_revenue + freight_total)) > 1
