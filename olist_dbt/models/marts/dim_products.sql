with products as (

    select * from {{ ref('stg_products') }}

),

translation as (

    select * from {{ ref('stg_product_category_translation') }}

)

select
    p.product_id,
    coalesce(t.category_name_en, p.category_name_pt, 'unknown') as category_name,
    p.category_name_pt,
    p.photos_qty,
    p.weight_g,
    p.length_cm,
    p.height_cm,
    p.width_cm
from products p
left join translation t
    on p.category_name_pt = t.category_name_pt
