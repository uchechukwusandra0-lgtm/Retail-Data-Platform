create schema if not exists staging;
create schema if not exists analytics;

create table if not exists staging.categories (
    category_id    int primary key,
    category_name  text,
    description    text,
    created_at     timestamptz,
    updated_at     timestamptz
);

create table if not exists staging.customers (
    customer_id    bigint primary key,
    first_name     text,
    last_name      text,
    email          text,
    phone          text,
    signup_date    date,
    is_active      boolean,
    created_at     timestamptz,
    updated_at     timestamptz
);

create table if not exists staging.addresses (
    address_id     bigint primary key,
    customer_id    bigint,
    address_type   text,
    address_line   text,
    city           text,
    state          text,
    country        text,
    postal_code    text,
    is_default     boolean,
    created_at     timestamptz,
    updated_at     timestamptz
);

create table if not exists staging.products (
    product_id     bigint primary key,
    category_id    int,
    sku            text,
    product_name   text,
    unit_price     numeric,
    cost_price     numeric,
    is_active      boolean,
    created_at     timestamptz,
    updated_at     timestamptz
);

create table if not exists staging.orders (
    order_id            bigint primary key,
    customer_id         bigint,
    shipping_address_id bigint,
    order_date          timestamptz,
    status              text,
    total_amount        numeric,
    created_at          timestamptz,
    updated_at          timestamptz
);

create table if not exists staging.order_items (
    order_item_id  bigint primary key,
    order_id       bigint,
    product_id     bigint,
    quantity       int,
    unit_price     numeric,
    discount_pct   numeric,
    created_at     timestamptz,
    updated_at     timestamptz
);

create table if not exists staging.payments (
    payment_id      bigint primary key,
    order_id        bigint,
    payment_method  text,
    payment_status  text,
    amount          numeric,
    transaction_ref text,
    paid_at         timestamptz,
    created_at      timestamptz,
    updated_at      timestamptz
);