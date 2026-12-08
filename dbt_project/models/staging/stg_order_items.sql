select
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    coalesce(discount_pct, 0) as discount_pct,
    quantity * unit_price::numeric * (1 - coalesce(discount_pct, 0) / 100.0) as line_total,
    updated_at
from {{ source('raw', 'order_items') }}
where quantity > 0
  and unit_price >= 0
  and order_id is not null
  and product_id is not null