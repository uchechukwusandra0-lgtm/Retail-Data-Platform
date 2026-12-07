select
    {{ dbt_utils.generate_surrogate_key(['order_id']) }} as order_key,
    order_id,
    {{ dbt_utils.generate_surrogate_key(['customer_id']) }} as customer_key,
    {{ dbt_utils.generate_surrogate_key(['shipping_address_id']) }} as shipping_address_key,
    {{ dbt_utils.generate_surrogate_key(['order_date']) }} as date_key,
    order_date,
    status,
    total_amount
from {{ ref('stg_orders') }}