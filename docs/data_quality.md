-- How big is each table?
select count(*) from staging.customers;
select count(*) from staging.order_items;
-- Result = count : 3651

-- Missing values
select
    count(*) filter (where email is null)      as missing_email,
    count(*) filter (where phone is null)      as missing_phone,
    count(*) filter (where first_name is null) as missing_first_name
from staging.customers;
-- Result 
-missing email : 15,
-missing phone : 12,
-missing first name : 0

-- Duplicate emails
select lower(trim(email)) as email, count(*) as copies
from staging.customers
group by 1
having count(*) > 1
order by copies desc;
-- Result:
-- NULL email appears 15 times -> 15 customers have no email
-- Many real emails appear 2 times each, for example:
    - funke.lawal37@example.com - 2 copies
    - sada.adeleke36@example.com - 2 copies
    - halima.okonkwo36@example.com - 2 copies
    - tunde.aze33@example.com - 2 copies
    - fatima.nwosu32@example.com - 2 copies
    - chioma.balogun41@example.com - 2 copies

--Payment Methods in staging.payments
select payment_method, count(*) from staging.payments group by 1 order by 2 desc;
--Result:
 -bank_transfer - 340
 -card - 327
 -pay_on_delivery - 313
 -cash - 307
 -wallet - 207
Total payments checked: 1,494

-- Invalid numbers
select count(*) from staging.order_items where quantity <= 0;
select count(*) from staging.products where unit_price <= 0 or cost_price < 0;
select count(*) from staging.order_items where discount_pct < 0 or discount_pct > 100;
-- Result = count : 0

-- Orders whose total does not match their items
select o.order_id, o.total_amount,
       sum(i.quantity * i.unit_price * (1 - i.discount_pct / 100)) as items_total
from staging.orders o
join staging.order_items i on i.order_id = o.order_id
group by o.order_id, o.total_amount
having abs(o.total_amount - sum(i.quantity * i.unit_price * (1 - i.discount_pct / 100))) > 0.01
limit 20;
Result - Examples:
 -order_id 400 - total_amount 20500.0 - items_total 19000.0 - difference 1500
 -order_id 600 - total_amount 70975.0 - items_total 69475.0 - difference 1500
 -order_id 1200 - total_amount 21525.0 - items_total 20025.0 - difference 1500
 -order_id 1400 - total_amount 66000.0 - items_total 64500.0 - difference 1500
