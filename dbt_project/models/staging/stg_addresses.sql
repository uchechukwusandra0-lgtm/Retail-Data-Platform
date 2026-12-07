with ranked as (
    select
        address_id,
        customer_id,
        lower(trim(address_type)) as address_type,
        lower(trim(city)) as city,
        lower(trim(state)) as state,
        lower(trim(country)) as country,
        nullif(trim(postal_code), '') as postal_code,
        nullif(trim(address_line), '') as address_line,
        coalesce(is_default, false) as is_default,
        created_at,
        updated_at,
        row_number() over (
            partition by address_id order by updated_at desc
        ) as rn
    from {{ source('raw', 'addresses') }}
)

select
    address_id,
    customer_id,
    address_type,
    address_line,
    city,
    state,
    country,
    postal_code,
    is_default,
    created_at,
    updated_at
from ranked
where rn = 1
  and customer_id is not null