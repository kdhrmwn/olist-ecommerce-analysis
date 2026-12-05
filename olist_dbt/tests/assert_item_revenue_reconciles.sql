-- Fails if total item revenue differs between staging and the fact table (fan-out or lost rows).
select *
from (
    select
        (select sum(price) from {{ ref('stg_order_items') }}) as stg_revenue,
        (select sum(price) from {{ ref('fct_order_items') }}) as fct_revenue
)
where abs(stg_revenue - fct_revenue) > 0.01
