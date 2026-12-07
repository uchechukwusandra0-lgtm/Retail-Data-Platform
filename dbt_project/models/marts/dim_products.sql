select
    {{ dbt_utils.generate_surrogate_key(['product_id']) }} as product_key,
    product_id,
    category_id,
    product_name,
    sku,
    unit_price,
    is_active
from {{ ref('stg_products') }}