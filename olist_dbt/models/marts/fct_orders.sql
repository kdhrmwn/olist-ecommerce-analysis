-- Grain: one row per order (order_id).
-- Items, payments and reviews are each aggregated to one row per order BEFORE joining,
-- so joining them cannot multiply order rows or inflate revenue.

with orders as (

    select * from {{ ref('stg_orders') }}

),

customers as (

    select * from {{ ref('stg_customers') }}

),

items as (

    select
        order_id,
        count(*)           as item_count,
        sum(price)         as items_revenue,
        sum(freight_value) as freight_total
    from {{ ref('stg_order_items') }}
    group by order_id

),

payments as (

    select
        order_id,
        count(*)           as payment_count,
        sum(payment_value) as payment_total
    from {{ ref('stg_order_payments') }}
    group by order_id

),

latest_review as (

    select order_id, review_score
    from (
        select
            order_id,
            review_score,
            row_number() over (
                partition by order_id
                order by review_answered_at desc nulls last,
                         review_created_at desc nulls last
            ) as rn
        from {{ ref('stg_order_reviews') }}
    )
    where rn = 1

),

joined as (

    select
        o.order_id,
        o.customer_id,
        c.customer_unique_id,
        c.city   as customer_city,
        c.state  as customer_state,
        o.order_status,
        o.order_status = 'delivered'                          as is_delivered,
        o.purchased_at,
        cast(date_trunc('month', o.purchased_at) as date)     as purchase_month,
        o.delivered_at,
        o.estimated_delivery_at,
        coalesce(i.item_count, 0)                             as item_count,
        coalesce(i.items_revenue, 0)                          as items_revenue,
        coalesce(i.freight_total, 0)                          as freight_total,
        p.payment_total,
        r.review_score,
        date_diff('day', o.purchased_at, o.delivered_at)             as delivery_days,
        date_diff('day', o.purchased_at, o.estimated_delivery_at)    as estimated_days,
        date_diff('day', o.estimated_delivery_at, o.delivered_at)    as delivery_delay_days,
        o.delivered_at > o.estimated_delivery_at                     as is_late
    from orders o
    left join customers c       on o.customer_id = c.customer_id
    left join items i           on o.order_id = i.order_id
    left join payments p        on o.order_id = p.order_id
    left join latest_review r   on o.order_id = r.order_id

)

select
    *,
    row_number() over (
        partition by customer_unique_id
        order by purchased_at, order_id
    ) as customer_order_number
from joined
