with ranked as (
    select
        category_id,
        lower(trim(category_name)) as category_name,
        lower(trim(description)) as description,
        created_at,
        updated_at,
        row_number() over (
            partition by category_id order by updated_at desc
        ) as rn
    from {{ source('raw', 'categories') }}
)

select
    category_id,
    category_name,
    description,
    created_at,
    updated_at
from ranked
where rn = 1
  and category_name is not null