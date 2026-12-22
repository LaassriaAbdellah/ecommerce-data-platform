-- Create and populate ONLY absent tables. Existing tables are never refreshed.

-- Snapshot bootstrap, not incremental ingestion. See docs/ANALYTICS.md.

-- Requires all staging views. Fixed calendar: 2016-01-01 to 2020-12-31.

BEGIN;

CREATE SCHEMA IF NOT EXISTS marts;

DO $bootstrap$
BEGIN
IF to_regclass('marts.dim_customers') IS NULL THEN
CREATE TABLE IF NOT EXISTS marts.dim_customers (
    "customer_id" character varying(50) NOT NULL,
    "customer_unique_id" character varying(50),
    "customer_zip_code_prefix" integer,
    "customer_city" text,
    "customer_state" character varying(10),
    CONSTRAINT "dim_customers_pkey" PRIMARY KEY (customer_id)
);
INSERT INTO marts.dim_customers ("customer_id","customer_unique_id","customer_zip_code_prefix","customer_city","customer_state")
SELECT customer_id,customer_unique_id,customer_zip_code_prefix,customer_city,customer_state
FROM staging.stg_customers;
END IF;
END
$bootstrap$;

DO $bootstrap$
BEGIN
IF to_regclass('marts.dim_products') IS NULL THEN
CREATE TABLE IF NOT EXISTS marts.dim_products (
    "product_id" character varying(50) NOT NULL,
    "product_category_name" text,
    "category_name_english" text,
    "product_weight_g" numeric,
    "product_length_cm" numeric,
    "product_height_cm" numeric,
    "product_width_cm" numeric,
    "product_volume_cm3" numeric,
    "product_photos_qty" integer,
    CONSTRAINT "dim_products_pkey" PRIMARY KEY (product_id)
);
INSERT INTO marts.dim_products ("product_id","product_category_name","category_name_english","product_weight_g","product_length_cm","product_height_cm","product_width_cm","product_volume_cm3","product_photos_qty")
SELECT p.product_id,p.product_category_name,t.category_name_english,
p.product_weight_g,p.product_length_cm,p.product_height_cm,p.product_width_cm,
p.product_volume_cm3,p.product_photos_qty
FROM staging.stg_products p LEFT JOIN staging.stg_category_translation t USING(product_category_name);
END IF;
END
$bootstrap$;

DO $bootstrap$
BEGIN
IF to_regclass('marts.dim_sellers') IS NULL THEN
CREATE TABLE IF NOT EXISTS marts.dim_sellers (
    "seller_id" character varying(50) NOT NULL,
    "seller_zip_code_prefix" integer,
    "seller_city" text,
    "seller_state" character varying(10),
    "latitude" numeric,
    "longitude" numeric,
    CONSTRAINT "dim_sellers_pkey" PRIMARY KEY (seller_id)
);
INSERT INTO marts.dim_sellers ("seller_id","seller_zip_code_prefix","seller_city","seller_state","latitude","longitude")
SELECT s.seller_id,s.seller_zip_code_prefix,s.seller_city,s.seller_state,
g.latitude,g.longitude FROM staging.stg_sellers s LEFT JOIN staging.geo_zip_reference g
ON g.geolocation_zip_code_prefix=s.seller_zip_code_prefix;
END IF;
END
$bootstrap$;

DO $bootstrap$
BEGIN
IF to_regclass('marts.dim_date') IS NULL THEN
CREATE TABLE IF NOT EXISTS marts.dim_date (
    "date_id" date NOT NULL,
    "year" integer,
    "month" integer,
    "day" integer,
    "quarter" integer,
    "day_of_week" integer,
    "month_name" text,
    "is_weekend" boolean,
    CONSTRAINT "dim_date_pkey" PRIMARY KEY (date_id)
);
INSERT INTO marts.dim_date ("date_id","year","month","day","quarter","day_of_week","month_name","is_weekend")
SELECT d::date,extract(year FROM d)::integer,extract(month FROM d)::integer,
extract(day FROM d)::integer,extract(quarter FROM d)::integer,
extract(dow FROM d)::integer,to_char(d,'Month'),extract(dow FROM d) IN (0,6)
FROM generate_series('2016-01-01'::date,'2020-12-31'::date,interval '1 day') d;
END IF;
END
$bootstrap$;

DO $bootstrap$
BEGIN
IF to_regclass('marts.fact_orders') IS NULL THEN
CREATE TABLE IF NOT EXISTS marts.fact_orders (
    "order_id" character varying(50) NOT NULL,
    "customer_id" character varying(50),
    "purchase_date" date,
    "order_status" text,
    "items_count" integer,
    "products_amount" numeric(14,2),
    "freight_amount" numeric(14,2),
    "order_total" numeric(14,2),
    "total_paid" numeric(14,2),
    "delivery_days" integer,
    "delivery_delay_days" integer,
    "quality_status" text,
    CONSTRAINT "fact_orders_pkey" PRIMARY KEY (order_id),
    CONSTRAINT "fact_orders_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES marts.dim_customers(customer_id),
    CONSTRAINT "fact_orders_purchase_date_fkey" FOREIGN KEY (purchase_date) REFERENCES marts.dim_date(date_id)
);
INSERT INTO marts.fact_orders ("order_id","customer_id","purchase_date","order_status","items_count","products_amount","freight_amount","order_total","total_paid","delivery_days","delivery_delay_days","quality_status")
WITH items AS (SELECT order_id,count(*)::integer AS items_count,
sum(price) AS products_amount,sum(freight_value) AS freight_amount,sum(total_item_value) AS order_total
FROM staging.stg_order_items GROUP BY order_id),
payments AS (SELECT order_id,sum(payment_value) AS total_paid FROM staging.stg_payments GROUP BY order_id)
SELECT o.order_id,o.customer_id,o.purchase_date,o.order_status,coalesce(i.items_count,0),
i.products_amount,i.freight_amount,i.order_total,p.total_paid,o.delivery_days,o.delivery_delay_days,o.quality_status
FROM staging.stg_orders o LEFT JOIN items i USING(order_id) LEFT JOIN payments p USING(order_id);
END IF;
END
$bootstrap$;

DO $bootstrap$
BEGIN
IF to_regclass('marts.fact_order_items') IS NULL THEN
CREATE TABLE IF NOT EXISTS marts.fact_order_items (
    "order_id" character varying(50) NOT NULL,
    "order_item_id" integer NOT NULL,
    "product_id" character varying(50),
    "seller_id" character varying(50),
    "price" numeric(14,2),
    "freight_value" numeric(14,2),
    "total_item_value" numeric(14,2),
    "quality_status" text,
    CONSTRAINT "fact_order_items_pkey" PRIMARY KEY (order_id, order_item_id),
    CONSTRAINT "fact_order_items_order_id_fkey" FOREIGN KEY (order_id) REFERENCES marts.fact_orders(order_id),
    CONSTRAINT "fact_order_items_product_id_fkey" FOREIGN KEY (product_id) REFERENCES marts.dim_products(product_id),
    CONSTRAINT "fact_order_items_seller_id_fkey" FOREIGN KEY (seller_id) REFERENCES marts.dim_sellers(seller_id)
);
INSERT INTO marts.fact_order_items ("order_id","order_item_id","product_id","seller_id","price","freight_value","total_item_value","quality_status")
SELECT order_id,order_item_id,product_id,seller_id,price,freight_value,
total_item_value,quality_status FROM staging.stg_order_items;
END IF;
END
$bootstrap$;

DO $bootstrap$
BEGIN
IF to_regclass('marts.fact_payments') IS NULL THEN
CREATE TABLE IF NOT EXISTS marts.fact_payments (
    "order_id" character varying(50) NOT NULL,
    "payment_sequential" integer NOT NULL,
    "payment_type" text,
    "payment_installments" integer,
    "payment_value" numeric(14,2),
    "quality_status" text,
    CONSTRAINT "fact_payments_pkey" PRIMARY KEY (order_id, payment_sequential),
    CONSTRAINT "fact_payments_order_id_fkey" FOREIGN KEY (order_id) REFERENCES marts.fact_orders(order_id)
);
INSERT INTO marts.fact_payments ("order_id","payment_sequential","payment_type","payment_installments","payment_value","quality_status")
SELECT order_id,payment_sequential,payment_type,payment_installments,payment_value,
quality_status FROM staging.stg_payments;
END IF;
END
$bootstrap$;

COMMIT;
