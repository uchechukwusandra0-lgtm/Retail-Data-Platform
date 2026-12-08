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

```mermaid
erDiagram
    DIM_CUSTOMER ||--o{ FACT_ORDER_ITEMS : "buys"
    DIM_PRODUCT ||--o{ FACT_ORDER_ITEMS : "sold as"
    DIM_CATEGORY ||--o{ DIM_PRODUCT : "classifies"
    DIM_ADDRESS ||--o{ FACT_ORDERS : "ships to"
    DIM_DATE ||--o{ FACT_ORDERS : "on"
    FACT_ORDERS ||--|{ FACT_ORDER_ITEMS : "contains"
    FACT_ORDERS ||--o{ FACT_PAYMENT : "paid by"

    DIM_CUSTOMER {
        text customer_key PK "surrogate, dbt_utils.generate_surrogate_key"
        bigint customer_id
        text first_name
        text last_name
        text email
        text phone
        date signup_date
        boolean is_active
    }

    DIM_ADDRESS {
        text address_key PK
        bigint address_id
        bigint customer_id FK
        text address_type
        text address_line
        text city
        text state
        text region "from seed state_region"
        text country
        text postal_code
        boolean is_default
    }

    DIM_PRODUCT {
        text product_key PK
        bigint product_id
        bigint category_id FK
        text product_name
        text sku
        numeric unit_price
        boolean is_active
    }

    DIM_CATEGORY {
        text category_key PK
        int category_id
        text category_name
        text description
    }

    DIM_DATE {
        int date_key PK "YYYYMMDD"
        date full_date
        int year
        int month
        int day
        int day_of_week
        text day_name
    }

    FACT_ORDERS {
        text order_key PK
        bigint order_id
        text customer_key FK
        text shipping_address_key FK
        int date_key FK
        timestamptz order_date
        text status
        numeric total_amount
    }

    FACT_ORDER_ITEMS {
        text order_item_key PK
        bigint order_item_id
        text order_key FK
        text product_key FK
        int quantity
        numeric unit_price
        numeric discount_pct
        numeric line_total "quantity * unit_price * (1 - discount_pct/100)"
    }

    FACT_PAYMENT {
        text payment_key PK
        bigint payment_id
        text order_key FK
        text payment_method
        text payment_status
        numeric amount
        text transaction_ref
        timestamptz paid_at
    }

      ##
