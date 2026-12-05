-- Fails if joins added or dropped orders in fct_orders.
select *
from (
    select
        (select count(*) from {{ ref('stg_orders') }}) as stg_rows,
        (select count(*) from {{ ref('fct_orders') }}) as fct_rows
)
where stg_rows != fct_rows
