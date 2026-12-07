select
    {{ dbt_utils.generate_surrogate_key(['address_id']) }} as address_key,
    address_id,
    customer_id,
    address_type,
    address_line,
    city,
    state,
    postal_code,
    country,
    is_default
from {{ ref('stg_addresses') }}