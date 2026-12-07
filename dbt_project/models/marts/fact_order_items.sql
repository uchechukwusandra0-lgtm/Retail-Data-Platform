select
    {{ dbt_utils.generate_surrogate_key(['order_item_id']) }} as order_item_key,
    order_item_id,
    order_id,
    {{ dbt_utils.generate_surrogate_key(['order_id']) }} as order_key,
    {{ dbt_utils.generate_surrogate_key(['product_id']) }} as product_key,
    quantity,
    unit_price,
    line_total
from {{ ref('stg_order_items') }}