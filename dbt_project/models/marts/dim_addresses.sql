select
    {{ dbt_utils.generate_surrogate_key(['address_id']) }} as address_key,
    a.address_id,
    a.customer_id,
    a.address_type,
    a.address_line,
    a.city,
    a.state,
    sr.region as region,
    a.postal_code,
    a.country,
    a.is_default
from {{ ref('stg_addresses') }} as a
left join {{ ref('state_region') }} as sr
  on a.state = sr.state
