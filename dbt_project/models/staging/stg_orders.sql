with ranked as (
    select
        order_id,
        customer_id,
        shipping_address_id,
        order_date,
        lower(trim(status)) as status,
        total_amount::numeric as total_amount,
        created_at,
        updated_at,
        row_number() over (
            partition by order_id order by updated_at desc
        ) as rn
    from {{ source('raw', 'orders') }}
)

select
    order_id,
    customer_id,
    shipping_address_id,
    order_date,
    status,
    total_amount,
    created_at,
    updated_at
from ranked
where rn = 1
  and total_amount > 0
  and customer_id is not null