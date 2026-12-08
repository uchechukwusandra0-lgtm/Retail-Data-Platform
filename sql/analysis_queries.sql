--Question 1: monthly revenue and change from last month 
with monthly as (
    select
        date_trunc('month', d.full_date)::date as month,
        sum(f.line_total) as revenue
    from analytics_analytics.fact_order_items f
    join analytics_analytics.fact_orders o
      on o.order_key = f.order_key
    join analytics_analytics.dim_dates d
      on d.date_key = o.date_key
    where o.status not in ('cancelled', 'refunded')
    group by 1
)
select
    month,
    revenue,
    lag(revenue) over (order by month) as previous_month,
    round(
        100.0 * (revenue - lag(revenue) over (order by month))
        / nullif(lag(revenue) over (order by month), 0)
    , 1) as pct_change
from monthly
order by month;

-- RESULT EXPLANATION - MONTH-OVER-MONTH REVENUE
What The Result Shows:
The query returned 12 rows, one for each month from January 2026
to December 2026. Each row has 4 columns: month, revenue,
previous_month, and pct_change.

1. January 2026 - The Baseline:
Revenue = about 319,875. previous_month = NULL, pct_change = NULL.
This is correct. January is the first month in the data, so there
is no previous month to compare it to. You cannot calculate a
percentage change without a previous month.

2. February 2026 - The Big Jump:
Revenue = about 3,407,110. previous_month = 319,875.
pct_change = +965.9%.
This is the biggest growth in the whole year. It does not mean
February was 10x better than normal. It means January was very
low. January was likely an incomplete month, or the business just
started. So February looks huge because it is compared to a very
small January.

3. March To December - Normal, But Unstable:
After February, revenue stays between about 3.4M and 10M per month,
but it goes up and down every few months:
- Small stable months: March +0.7%, September +0.4%, October -0.4%.
  These mean revenue almost did not change vs last month.
- Strong growth months: April +44.6%, June +79.1%, July +37.6%,
  December +30.2%. These are good months where sales grew well.
- Drop months: May -31.8%, November -24.9%. These are bad months
  where sales fell sharply vs last month.

4. Overall Pattern:
The business did not grow steadily. It grew in jumps, then fell,
then grew again. This is called volatility. The highest revenue
months are around October/November (about 10M), the lowest real
month after January is March (about 3.4M).

5. What This Means For The Business:
- Do not judge the business by February +965.9% alone. That number
  is misleading because January was too low.
- The real story is March to December: growth is unstable.
- The business should find out why May and November dropped,
  and why June and April grew, so it can fix the drops and
  repeat the growth.
- Excluding cancelled and refunded orders makes this result
  trustworthy, because it shows only money the business actually kept.

  --Question 2: top 5 products by revenue in each category
 with product_revenue as (
    select
        c.category_name,
        p.product_name,
        sum(f.line_total) as revenue
    from analytics_analytics.fact_order_items f
    join analytics_analytics.dim_products p
      on p.product_key = f.product_key
    join analytics_analytics.dim_categories c
      on c.category_id = p.category_id
    group by 1, 2
),
ranked as (
    select *,
        rank() over (partition by category_name order by revenue desc) as rnk
    from product_revenue
)
select category_name, product_name, revenue, rnk
from ranked
where rnk <= 5
order by category_name, rnk;

--RESULT EXPLANATION - TOP 5 PRODUCTS PER CATEGORY
What The Result Shows:
The query returned 40 rows. Each category has exactly 5 rows,
ranked 1 to 5 by revenue. rnk = 1 means the highest revenue
product in that category, rnk = 5 means the 5th highest.

How Ranking Works:
RANK() OVER (PARTITION BY category_name ORDER BY revenue DESC)
means ranking restarts for each category. So No.1 in Beauty does
not compete with No.1 in Electronics. Each category gets its own
1,2,3,4,5. That is why we use PARTITION BY, not one global ranking.
revenue = SUM(line_total) for that product across all orders.

Top Product In Each Category (rnk = 1):
- Beauty & Personal Care: electric shaver - about 2,112,075
  Next: perfume spray 2,078,400, hair dryer 1,853,300,
  face cleanser 980,000, body lotion 730,440.
  Meaning: Beauty is driven by grooming / appliances, not just
  cheap lotions.

- Books & Stationery: paperback novel - about 723,000
  Next: desk organizer 628,200.
  Meaning: Books category is the smallest. Its No.1 (723k) is
  less than the No.5 of Beauty (730k). Low price = low revenue
  even if many people buy it.

- Electronics: bluetooth speaker - about 1,872,750
  Next: wireless earbuds, phone charger, etc.
  Meaning: Electronics No.1 is high because unit price is high.
  One speaker gives more revenue than many cheap items.

- Fashion: leather sneakers - about 2,701,500 (highest fashion)
  Next: backpack 2,250,400, ankara shirt 1,842,200, sunglasses 1,010,000.
  Meaning: Fashion is driven by footwear and bags, not small accessories.

- Groceries: tomato paste carton - about 1,709,800
  Next: rice 5kg 1,518,750, vegetable oil 5L 1,177,500,
  instant noodles carton 844,875.
  Meaning: Groceries are daily essentials. They sell in bulk
  cartons/bags, so revenue is high even though unit price is low.

- Home & Kitchen: electric kettle - about 1,916,000
  Next: rice cooker, dinner set, non-stick frying pan 1,617,700.
  Meaning: Home is driven by appliances again, like Beauty.

- Sports & Outdoors: dumbbell set / football - about 1,600,000+
  Next: yoga mat, running shorts 753,900, water bottle 600,350.
  Meaning: Heavy equipment beats small accessories.

- Toys & Games: doll house - about 2,367,425 (highest toys)
  Next: remote control car 2,071,250, building blocks 1,627,350,
  board game 1,368,750, jigsaw puzzle 853,400.
  Meaning: Big toys make more money than small puzzles.

Key Findings For Report:
1. Revenue is NOT about quantity alone. A product can be No.1
   because it is expensive (bluetooth speaker, electric shaver)
   OR because it sells in bulk (tomato paste carton, rice 5kg).
2. The gap inside a category is big. Example Beauty: No.1
   2.1M vs No.5 730k - almost 3x difference. The top 1-2 products
   carry the category.
3. Categories are very unequal. Fashion No.1 (2.7M) and Toys No.1
   (2.3M) are much bigger than Books No.1 (723k). The business
   should not treat all categories the same.
4. Business recommendation: Keep stock of the rnk 1 and 2 products
   in each category first, promote them, never let them go out
   of stock. For low categories like Books, do not expect them
   to beat Electronics - focus on volume instead.


--Question 3: customer lifetime value and tier 
with ltv as (
    select
        c.customer_id,
        c.first_name,
        c.last_name,
        sum(f.line_total) as lifetime_value
    from analytics_analytics.fact_order_items f
    join analytics_analytics.fact_orders o
      on o.order_key = f.order_key
    join analytics_analytics.dim_customer c
      on c.customer_key = o.customer_key
    where o.status not in ('cancelled', 'refunded')
    group by 1, 2, 3
),
tiered as (
    select *,
        ntile(3) over (order by lifetime_value desc) as bucket
    from ltv
)
select customer_id, first_name, last_name, lifetime_value,
    case bucket when 1 then 'Gold' when 2 then 'Silver' else 'Bronze' end as tier
from tiered
order by lifetime_value desc;

--RESULT EXPLANATION - CUSTOMER LIFETIME VALUE (LTV) + GOLD / SILVER / BRONZE
What The Result Shows:
The query returned one row per customer. Each row has:
customer_id, first_name, last_name, lifetime_value, tier.

lifetime_value = total money that one customer has ever spent
in the whole data, after removing cancelled and refunded orders.
It is SUM(line_total) for that customer. It is NOT one order,
it is all their orders added together.

How The Tier Works:
NTILE(3) OVER (ORDER BY lifetime_value DESC) splits all customers
into 3 EQUAL groups by money spent:
- Bucket 1 = Gold = Top 1/3 of customers (highest spenders)
- Bucket 2 = Silver = Middle 1/3
- Bucket 3 = Bronze = Bottom 1/3 (lowest spenders)

We have about 310 customers in dim_customer, so each tier is
about 103 customers: ~103 Gold, ~103 Silver, ~103 Bronze.
Gold is NOT a fixed amount like "above 500k". It is relative.
Gold simply means "you are in the top third". If a new big
customer joins tomorrow, the Gold cut-off will move up.

What The Top Of Your Result Shows:
Sorted by lifetime_value desc, the very top is Gold:
- No.1: Yusuf Lawal (customer 148) - about 587,000+
  He is the highest-value customer in the whole business.
- Next Gold: Emeka Musa - about 365,000+, Funke Adeyemi -
  about 362,000+, Amina Okafor - about 354,000+,
  Bola Obi - about 354,000+, Uche Okonkwo - about 349,000+.
- Even the bottom of Gold in your scroll is still high,
  around 220,000 - 240,000. So to be Gold, a customer must
  have spent roughly above 220k in total.

That is why in your video the first 100 rows are all Gold.
Silver and Bronze are below, after you scroll past all Gold.
You need to scroll down past ~103 rows to see Silver, then
past ~206 rows to see Bronze.

Key Findings For Report:
1. Value is very concentrated. The top customer (Yusuf Lawal,
   ~587k) spent almost 3x more than the bottom Gold customer
   (~220k). And bottom Gold spent far more than a Bronze
   customer. A small group of customers drives most revenue.
2. Gold customers are the VIPs. Losing one Gold customer hurts
   more than losing 5 Bronze customers. Business should protect
   them first: fast delivery, good service, early access to
   new products, thank-you offers.
3. Silver customers are the growth opportunity. They already
   buy, they are in the middle. Small push (e.g. recommend
   Top 5 products from last query) can move them to Gold.
4. Bronze customers are not bad customers. They are new,
   one-time, or low-spend customers. Do not spend expensive
   marketing on them yet. Focus on making their first experience
   good so they come back.
5. Business recommendation: Treat tiers differently.
   Gold = retain, Silver = grow, Bronze = activate.


--Question 4: payment success rate by method
select
    lower(trim(payment_method)) as payment_method,
    count(*) as attempts,
    count(*) filter (where lower(trim(payment_status)) in ('success', 'successful', 'paid', 'completed')) as successes,
    round(
        100.0 * count(*) filter (where lower(trim(payment_status)) in ('success', 'successful', 'paid', 'completed'))
        / count(*)
    , 1) as success_rate_pct
from analytics_staging.stg_payments
group by 1
order by success_rate_pct desc;

--RESULT EXPLANATION - PAYMENT SUCCESS RATE BY METHOD
What The Result Shows:
The query returned 5 rows, one for each payment method.
Each row has: payment_method, attempts, successes, success_rate_pct.

attempts = total number of times customers tried to pay with that method
successes = how many of those tries had status = success / successful / paid / completed
success_rate_pct = successes / attempts * 100

The Result Table:
- pay_on_delivery: 313 attempts, 249 successes, 79.6%
- bank_transfer: 349 attempts, 277 successes, 79.4%
- wallet: 307 attempts, 233 successes, 75.9%
- ussd: 327 attempts, 247 successes, 75.5%
- card: 287 attempts, 216 successes, 75.3%

Total: 1,583 attempts, 1,222 successes
Overall success rate = 1,222 / 1,583 = 77.2%
Overall failure rate = 22.8% - about 1 in every 4 payments fails.

1. Best Method - pay_on_delivery (79.6%):
Pay on delivery is highest, but only slightly. It makes sense:
customer pays when they see the product, so no bank network,
no card decline, no wrong PIN. But 79.6% still means 64
deliveries (313 - 249) did NOT result in payment - customer
rejected, not at home, or no cash. So pay on delivery is not
perfect, it just fails differently.

2. Second Best - bank_transfer (79.4%):
Almost the same as pay on delivery (79.6% vs 79.4% = only 0.2%
difference). It also has the highest attempts (349), so it is
both popular AND reliable. Customers trust bank transfer.

3. Middle - wallet (75.9%) and ussd (75.5%):
Both are around 75-76%. They need phone network / app to work.
If network fails or balance is low, payment fails.

4. Worst Method - card (75.3%):
Card is lowest, but only 4.3% below the best (79.6% - 75.3%).
Card had 287 attempts, 216 successes, so 71 card payments
failed. Common reasons: expired card, insufficient funds,
bank decline, wrong OTP, network timeout.

Key Finding For Report:
The gap is VERY SMALL. Best 79.6% vs worst 75.3% = only 4.3%
difference. This means NO payment method is clearly better
than the others. The problem is NOT the method, the problem
is the SYSTEM as a whole: 22.8% of ALL payments fail, no
matter the method.

If one method was 95% and another was 50%, we would say
"push everyone to the 95% method". Here we cannot say that.
Pushing everyone to pay_on_delivery would only improve
success by ~4% and would bring new problems (delivery cost,
cash handling, fake orders).

Business Recommendation:
1. Do NOT force customers to one method. Keep all 5 methods,
   because customers choose what works for them.
2. Fix the common failure: investigate WHY 361 payments failed.
   Next query should be: count failed by payment_status -
   how many are failed, pending, declined, expired, etc.
   That will tell us if it is bank problem, network problem,
   or customer problem.
3. For card (lowest), add retry: if card fails, immediately
   offer bank_transfer or wallet as backup, before customer leaves.
4. For pay_on_delivery (highest attempts that still fail),
   confirm order by SMS/call before dispatch, to reduce
   64 failed deliveries.

--Question 5: new versus returning customers each month 
with first_order as (
    select customer_key, min(date_key) as first_date_key
    from analytics_analytics.fact_orders
    group by 1
),
monthly_customers as (
    select distinct
        date_trunc('month', d.full_date)::date as month,
        o.customer_key
    from analytics_analytics.fact_orders o
    join analytics_analytics.dim_dates d
      on d.date_key = o.date_key
)
select
    m.month,
    count(*) filter (where date_trunc('month', fd.full_date)::date = m.month) as new_customers,
    count(*) filter (where date_trunc('month', fd.full_date)::date < m.month) as returning_customers
from monthly_customers m
join first_order fo on fo.customer_key = m.customer_key
join analytics_analytics.dim_dates fd on fd.date_key = fo.first_date_key
group by 1
order by 1;

--RESULT EXPLANATION - NEW vs RETURNING CUSTOMERS PER MONTH
What The Result Shows:
The query returned 12 rows, one per month. Each row has:
month, new_customers, returning_customers.

new_customers = customer buying for the VERY FIRST TIME that month.
  Their first_order month = this month.
returning_customers = customer who bought this month, but had
  bought before. Their first_order month < this month.
A customer is counted ONCE per month, even if they bought 3 times
that month, because we used SELECT DISTINCT.

The Result Table (from your video):
2026-01: new 1, returning 0
2026-02: new 11, returning 1
2026-03: new 15, returning 1
2026-04: new 33, returning 6
2026-05: new 24, returning 18
2026-06: new 40, returning 28
2026-07: new 49, returning 41
2026-08: new 82, returning 62
2026-09: new 87, returning 68
2026-10: new 88, returning 92
2026-11: new 100, returning 72
2026-12: new 6, returning 6

1. January 2026 - The Start:
new 1, returning 0. This is correct. January is the first month
in the data, so nobody can be returning yet. Everyone is new.
It also confirms what we saw in the MoM revenue query: January
was very small / incomplete, only 1 new customer and very low revenue.

2. February To July - Growing By New Customers:
New is always bigger than returning.
Feb: 11 new vs 1 returning, Apr: 33 vs 6, Jul: 49 vs 41.
Meaning: The business was growing by FINDING new people.
Returning was still small because the customer base was still
small - there were not many old customers to come back yet.
This is normal for a young business.

3. August To September - Both Growing Fast:
Aug: 82 new vs 62 returning, Sep: 87 vs 68.
Both numbers jump together. The business is now getting many
new people AND keeping many old ones. This is the healthiest
phase. Total active customers that month = new + returning.
Sep total = 87 + 68 = 155 active customers that month.

4. October 2026 - The Turning Point:
Oct: new 88, returning 92.
This is the FIRST month where returning (92) beats new (88).
This is a very important moment. It means the business no
longer depends only on new people. Old customers now carry
the business. This is what every business wants - loyalty.

5. November 2026 - Peak New Customers:
Nov: new 100, returning 72. Total = 172 active, the highest
month in the year. New jumps again, maybe a promotion / campaign
month. Returning drops a little from Oct (92 to 72), but still high.

6. December 2026 - Incomplete Month:
Dec: new 6, returning 6. Total = 12 only.
Do NOT conclude that business crashed in December. Like January,
December is likely incomplete data - only a few days captured.
We saw the same pattern in MoM revenue: Dec revenue looked odd
because data stops early. Treat Dec as incomplete, not as failure.

Key Findings For Report:
1. The business changed from acquisition-led to retention-led.
   Early: 90%+ new. Late: ~50% new, ~50% returning.
   That is a sign of maturity and trust.
2. Returning customers are the stable base. By Oct-Nov,
   returning is 70-92 per month. Even if new customer marketing
   stopped for one month, the business would still have 70+
   customers buying.
3. New customers are still important. New never stops growing
   until Nov (1 -> 100). The business did not run out of new people.
4. Link to LTV query: The returning customers here are the same
   people who become Gold/Silver in the LTV query. A returning
   customer spends again, so their lifetime_value grows.
   Retention = higher LTV.
5. Business recommendation: Early months = spend on getting new
   customers. Later months = spend on keeping returning customers
   (good service, fast delivery, Gold tier rewards), because
   they are now half your business.
