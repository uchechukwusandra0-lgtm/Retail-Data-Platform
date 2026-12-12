## Table `dim_customer`

<<<<<<< HEAD

=======
>>>>>>> a62510c3624c62cc4e3b60049156da25144efe85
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

<<<<<<< HEAD

=======
>>>>>>> a62510c3624c62cc4e3b60049156da25144efe85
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

