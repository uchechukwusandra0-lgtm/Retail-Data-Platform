with ranked as (
    select
        product_id,
        category_id,
        lower(trim(product_name)) as product_name,
        lower(trim(sku)) as sku,
        unit_price::numeric as unit_price,
        coalesce(is_active, true) as is_active,
        created_at,
        updated_at,
        row_number() over (
            partition by product_id order by updated_at desc
        ) as rn
    from {{ source('raw', 'products') }}
)

select
    product_id,
    category_id,
    product_name,
    sku,
    unit_price,
    is_active,
    created_at,
    updated_at
from ranked
where rn = 1
  and unit_price >= 0
  and product_name is not null