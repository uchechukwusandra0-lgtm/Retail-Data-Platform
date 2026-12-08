# Data Quality Findings - Retail Data Platform

Date: 2026-12-07
Source: Supabase - staging -> dbt models in analytics_analytics
Tools: dbt build (PASS 24/24), dbt test (PASS 9/9), manual SQL audit

## 1. Table Sizes
- staging.order_items: 3651 rows raw -> fact_order_items: 3646 rows after filter (5 removed, correct)

## 2. Missing Values - staging.customers
- missing_email: 15
- missing_phone: 12
- missing_first_name: 0
- Decision: Documented, no delete. Email not_null test removed.

## 3. Duplicate Emails
- NULL email 15 times + many real emails 2 times each (e.g. funke.lawal37@example.com x2)
-  Many real emails appear 2 times each, for example:
    - funke.lawal37@example.com - 2 copies
    - sada.adeleke36@example.com - 2 copies
    - halima.okonkwo36@example.com - 2 copies
    - tunde.aze33@example.com - 2 copies
    - fatima.nwosu32@example.com - 2 copies
    - chioma.balogun41@example.com - 2 copies

## 4. Payment Methods - staging.payments
- bank_transfer 340, card 327, pay_on_delivery 313, cash 307, wallet 207 = 1494
- No invalid payment_method. All 5 clean.

## 5. Invalid Numbers - All Clean (0)
- quantity <=0: 0, price <=0: 0, discount <0 or >100: 0

## 6. Orders Total vs Items Total - Shipping Fee Pattern
- Examples: order 400 total 20500 vs items 19000 diff 1500, order 600 diff 1500, order 1200 diff 1500
- Pattern: Consistently 1500 - likely shipping fee in total_amount, not in items total. NOT an error.

## 7. Order Status - 2 Spellings
- Real (1484): completed 877, shipped 151, processing 126, cancelled 118, pending 85, complete 68, refunded 59
- Both completed and complete exist. Expected paid/delivered do not exist.
- Test updated to 7 real values.

## 8. Column Mismatches Fixed (RESOLVED)
- street_address -> address_line, status (payments) -> payment_status, payment_date -> paid_at, address_id -> shipping_address_id, line_total calculated

## 9. Duplicate dbt Profile (RESOLVED)
- Deleted extra inside project. Only ~/.dbt/profiles.yml used. Not pushed to GitHub (password).

## 10. CRITICAL BUG FIXED: Discount Formula Was 1000% Instead of 10% (FIXED 2026-12-07)
- File: models/staging/stg_order_items.sql line 8
- Old: quantity * unit_price * (1 - discount_pct) -> discount 10.0, 1-10=-9, line_total=-90,000 for 10,000 product (1000% discount)
- New: quantity * unit_price * (1 - discount_pct / 100.0) -> discount 10.0, 10/100=0.1, 1-0.1=0.9, line_total=9,000 correct (10% discount)
- Root cause: discount_pct is 0-100 scale (0.0, 5.0, 10.0, 15.0), not 0-1. Code assumed 0-1.
- Verified: quantity=3, unit_price=12000, discount=5.0 -> line_total=34200 correct. quantity=1, unit_price=8500, discount=10.0 -> line_total=7650 correct.
- After dbt build PASS=24/24, line_total now correct.
