# Online Retail Data Platform

## Overview
An online retail company runs its store on a PostgreSQL database (source system).
Analysts cannot report on this database directly because the data is messy,
normalized for transactions, and changing every day.

This project builds a pipeline that:
1. Extracts data from the source database
2. Loads it into a separate data warehouse
3. Transforms it into a clean star schema with dbt
4. Answers 5 business questions with SQL

## Architecture

![Architecture](docs/architecture.png.jpg)

**Flow:**
Source DB (Supabase PostgreSQL, schema: `shop`, read-only)
  -> Extract + Load: Python (Full load for small tables, Incremental with `updated_at` watermark for `orders`, `order_items`, `payments`)
  -> Warehouse: `staging` schema (raw copies, `stg_*` models)
  -> dbt (staging -> marts, cleaning + tests + seed)
  -> Warehouse: `analytics` schema (star schema: facts + dimensions)
  -> SQL Analysis (5 business questions)

**Rule:** We only ever READ from the source database. All writes go to our own warehouse.

## Warehouse ERD (Star Schema)

This is our own warehouse ERD. The source ERD is the OLTP system (7 normalized tables).
Ours is the star schema we designed for reporting.

## Table `dim_customer`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `customer_key` | `text` |  Nullable |
| `customer_id` | `int8` |  Nullable |
| `first_name` | `text` |  Nullable |
| `last_name` | `text` |  Nullable |
| `email` | `text` |  Nullable |
| `signup_date` | `date` |  Nullable |
| `is_active` | `bool` |  Nullable |

## Table `fact_order_items`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `order_item_key` | `text` |  Nullable |
| `order_item_id` | `int8` |  Nullable |
| `order_id` | `int8` |  Nullable |
| `order_key` | `text` |  Nullable |
| `product_key` | `text` |  Nullable |
| `quantity` | `int4` |  Nullable |
| `unit_price` | `numeric` |  Nullable |
| `line_total` | `numeric` |  Nullable |

## Table `dim_addresses`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `address_key` | `text` |  Nullable |
| `address_id` | `int8` |  Nullable |
| `customer_id` | `int8` |  Nullable |
| `address_type` | `text` |  Nullable |
| `address_line` | `text` |  Nullable |
| `city` | `text` |  Nullable |
| `state` | `text` |  Nullable |
| `region` | `text` |  Nullable |
| `postal_code` | `text` |  Nullable |
| `country` | `text` |  Nullable |
| `is_default` | `bool` |  Nullable |

## Table `dim_categories`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `category_key` | `text` |  Nullable |
| `category_id` | `int4` |  Nullable |
| `category_name` | `text` |  Nullable |
| `description` | `text` |  Nullable |

## Table `fact_payment`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `payment_key` | `text` |  Nullable |
| `payment_id` | `int8` |  Nullable |
| `order_key` | `text` |  Nullable |
| `order_id` | `int8` |  Nullable |
| `payment_method` | `text` |  Nullable |
| `payment_status` | `text` |  Nullable |
| `amount` | `numeric` |  Nullable |
| `transaction_ref` | `text` |  Nullable |
| `paid_at` | `timestamptz` |  Nullable |

## Table `dim_dates`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `date_key` | `text` |  Nullable |
| `full_date` | `timestamptz` |  Nullable |
| `year` | `numeric` |  Nullable |
| `month` | `numeric` |  Nullable |
| `day` | `numeric` |  Nullable |
| `day_of_week` | `numeric` |  Nullable |
| `day_name` | `text` |  Nullable |
| `month_name` | `text` |  Nullable |

## Table `fact_orders`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `order_key` | `text` |  Nullable |
| `order_id` | `int8` |  Nullable |
| `customer_key` | `text` |  Nullable |
| `shipping_address_key` | `text` |  Nullable |
| `date_key` | `text` |  Nullable |
| `order_date` | `timestamptz` |  Nullable |
| `status` | `text` |  Nullable |
| `total_amount` | `numeric` |  Nullable |

## Table `dim_products`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `product_key` | `text` |  Nullable |
| `product_id` | `int8` |  Nullable |
| `category_id` | `int4` |  Nullable |
| `product_name` | `text` |  Nullable |
| `sku` | `text` |  Nullable |
| `unit_price` | `numeric` |  Nullable |
| `is_active` | `bool` |  Nullable |


## Grain
One row in fact_order_items = one product (one line) in one order.
Example: Order 400 with 3 products = 3 rows in fact_order_items, but 1 row in fact_orders.

## Design Decision
We used surrogate keys (customer_key, product_key, address_key, etc.) with
dbt_utils.generate_surrogate_key() instead of using raw IDs as keys. This keeps
keys stable even if source IDs change, and avoids clashes between tables.
We also added a seed state_region.csv to map state -> region
(e.g. lagos -> South West, kano -> North West), and joined it to dim_addresses
so analysts can report by region, not just by state.

## How To Run
# 1. Setup
git clone <your-repo-url>
cd retail-data-platform
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env

# 2. Extract + Load (Python)
python src/main.py

# 3. dbt
cd dbt_project
dbt deps
dbt seed
dbt build
dbt test

# 4. SQL Analysis
 Run queries in sql/analysis_queries.sql in Supabase SQL Editor

## Project Structure

```text
retail-data-platform/
├── README.md
├── .env.example
├── .gitignore
├── requirement.txt
├── watermark.json
├── docs/
│   ├── architecture.png
│   ├── warehouse_erd.md
│   ├── data_quality.md
│   └── run_history.md
├── sql/
│   ├── staging.sql
│   └── analysis_queries.sql
├── src/
│   ├── config.py
│   ├── db.py
│   ├── extract.py
│   ├── load.py
│   ├── logger.py
│   └── main.py
├── dbt_project/
│   ├── dbt_project.yml
│   ├── models/
│   │   ├── staging/
│   │   └── marts/
│   ├── seeds/
│   └── tests/
└── logs/
```

