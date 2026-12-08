<<<<<<< HEAD
erDiagram
    DIM_CUSTOMER ||--o{ FACT_ORDER_ITEMS : "buys"
    DIM_PRODUCT ||--o{ FACT_ORDER_ITEMS : "sold as"
    DIM_CATEGORY ||--o{ DIM_PRODUCT : "classifies"
    DIM_ADDRESS ||--o{ FACT_ORDERS : "ships to"
    DIM_DATE ||--o{ FACT_ORDERS : "on"
    FACT_ORDERS ||--|{ FACT_ORDER_ITEMS : "contains"
    FACT_ORDERS ||--o{ FACT_PAYMENT : "paid by"
=======

## Table `dim_customer`
>>>>>>> d4075f69941f281da6e6d9be30b0c4c5af269c31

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

<<<<<<< HEAD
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
=======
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

>>>>>>> d4075f69941f281da6e6d9be30b0c4c5af269c31
