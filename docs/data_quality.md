-- How big is each table?
select count(*) from staging.customers;
select count(*) from staging.order_items;


-- Missing values
select
    count(*) filter (where email is null)      as missing_email,
    count(*) filter (where phone is null)      as missing_phone,
    count(*) filter (where first_name is null) as missing_first_name
from staging.customers;


-- Duplicate emails
select lower(trim(email)) as email, count(*) as copies
from staging.customers
group by 1
having count(*) > 1
order by copies desc;


--Payment Methods in staging.payments
select payment_method, count(*) from staging.payments group by 1 order by 2 desc;


-- Invalid numbers
select count(*) from staging.order_items where quantity <= 0;
select count(*) from staging.products where unit_price <= 0 or cost_price < 0;
select count(*) from staging.order_items where discount_pct < 0 or discount_pct > 100;

-- Orders whose total does not match their items
select o.order_id, o.total_amount,
       sum(i.quantity * i.unit_price * (1 - i.discount_pct / 100)) as items_total
from staging.orders o
join staging.order_items i on i.order_id = o.order_id
group by o.order_id, o.total_amount
having abs(o.total_amount - sum(i.quantity * i.unit_price * (1 - i.discount_pct / 100))) > 0.01
limit 20;