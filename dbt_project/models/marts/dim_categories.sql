select
    {{ dbt_utils.generate_surrogate_key(['category_id']) }} as category_key,
    category_id,
    category_name,
    description
from {{ ref('stg_categories') }}