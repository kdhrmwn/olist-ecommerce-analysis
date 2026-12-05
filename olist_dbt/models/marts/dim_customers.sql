select
    customer_id,
    customer_unique_id,
    city,
    state,
    zip_code_prefix
from {{ ref('stg_customers') }}
