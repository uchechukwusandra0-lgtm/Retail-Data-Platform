select
    {{ dbt_utils.generate_surrogate_key(['order_date']) }} as date_key,
    order_date as full_date,
    extract(year from order_date) as year,
    extract(month from order_date) as month,
    extract(day from order_date) as day,
    extract(dow from order_date) as day_of_week,
    to_char(order_date, 'Day') as day_name,
    to_char(order_date, 'Month') as month_name
from {{ ref('stg_orders') }}