select
    {{ dbt_utils.generate_surrogate_key(['payment_id']) }} as payment_key,
    payment_id,
    {{ dbt_utils.generate_surrogate_key(['order_id']) }} as order_key,
    order_id,
    payment_method,
    payment_status,
    amount,
    transaction_ref,
    paid_at
from {{ ref('stg_payments') }}