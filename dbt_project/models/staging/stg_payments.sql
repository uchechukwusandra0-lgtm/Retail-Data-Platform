with ranked as (
    select
        payment_id,
        order_id,
        lower(trim(payment_method)) as payment_method,
        lower(trim(payment_status)) as payment_status,
        amount::numeric as amount,
        transaction_ref,
        paid_at,
        created_at,
        updated_at,
        row_number() over (
            partition by payment_id order by updated_at desc
        ) as rn
    from {{ source('raw', 'payments') }}
)

select
    payment_id,
    order_id,
    payment_method,
    payment_status,
    amount,
    transaction_ref,
    paid_at,
    created_at,
    updated_at
from ranked
where rn = 1
  and amount > 0
  and order_id is not null