-- Grain: one row per item in an order (order_item_key).
-- Wide on purpose: category and states are included so BI tools need no extra joins.

with items as (

    select * from {{ ref('stg_order_items') }}

),

orders as (

    select * from {{ ref('fct_orders') }}

),

products as (

    select * from {{ ref('dim_products') }}

),

sellers as (

    select * from {{ ref('dim_sellers') }}

)

select
    i.order_item_key,
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    o.customer_id,
    o.order_status,
    o.is_delivered,
    o.purchased_at,
    o.purchase_month,
    o.customer_state,
    s.state          as seller_state,
    p.category_name,
    i.price,
    i.freight_value,
    i.price + i.freight_value as item_total
from items i
left join orders o    on i.order_id = o.order_id
left join products p  on i.product_id = p.product_id
left join sellers s   on i.seller_id = s.seller_id
