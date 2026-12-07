with ranked as (
    select
        customer_id,
        initcap(trim(first_name))     as first_name,
        initcap(trim(last_name))      as last_name,
        lower(trim(email))            as email,
        nullif(trim(phone), '')       as phone,
        signup_date,
        coalesce(is_active, false)    as is_active,
        updated_at,
        row_number() over (
            partition by customer_id order by updated_at desc
        ) as rn
    from {{ source('raw', 'customers') }}
)

select customer_id, first_name, last_name, email, phone,
       signup_date, is_active, updated_at
from ranked
where rn = 1