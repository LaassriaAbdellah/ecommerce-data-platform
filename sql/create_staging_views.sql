-- ShopFlow: capture of existing PostgreSQL Staging views, 2026-10-28.
-- Prerequisite: the nine raw tables already exist with their current types.
-- Faithful catalog definitions; no new business rules or data cleanup.
-- Keep calendar-day delay calculations, SQL TRIM behavior and geographic AVG.
-- CREATE OR REPLACE preserves compatible existing views; incompatible schemas
-- fail the transaction rather than being dropped. No DROP/CASCADE/data loading.
-- This file was exported and checked in read-only mode, NOT applied to the DB.
--
-- Optional manual application FROM PROJECT ROOT (writes view definitions):
-- Get-Content -Raw -Encoding UTF8 .\sql\create_staging_views.sql |
--   docker exec -i shopflow_postgres psql -X -U shopflow -d shopflow_db -v ON_ERROR_STOP=1
-- ON_ERROR_STOP stops psql on failure; BEGIN/COMMIT make changes atomic.

BEGIN;

CREATE SCHEMA IF NOT EXISTS staging;

-- 1. stg_orders
CREATE OR REPLACE VIEW staging.stg_orders AS
SELECT order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    (order_purchase_timestamp)::date AS purchase_date,
    EXTRACT(year FROM order_purchase_timestamp) AS purchase_year,
    EXTRACT(month FROM order_purchase_timestamp) AS purchase_month,
    quality_status,
    quality_issue_count,
    quality_issues,
    ((order_delivered_customer_date)::date - (order_purchase_timestamp)::date) AS delivery_days,
    ((order_estimated_delivery_date)::date - (order_purchase_timestamp)::date) AS estimated_delivery_days,
    ((order_delivered_customer_date)::date - (order_estimated_delivery_date)::date) AS delivery_delay_days
   FROM raw.orders;

-- 2. stg_order_items
CREATE OR REPLACE VIEW staging.stg_order_items AS
SELECT order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value,
    (price + freight_value) AS total_item_value,
    quality_status,
    quality_issue_count,
    quality_issues
   FROM raw.order_items;

-- 3. stg_payments
CREATE OR REPLACE VIEW staging.stg_payments AS
SELECT order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    quality_status,
    quality_issue_count,
    quality_issues
   FROM raw.payments;

-- 4. stg_customers
CREATE OR REPLACE VIEW staging.stg_customers AS
SELECT customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    lower(TRIM(BOTH FROM customer_city)) AS customer_city,
    upper(TRIM(BOTH FROM customer_state)) AS customer_state,
    quality_status,
    quality_issue_count,
    quality_issues
   FROM raw.customers;

-- 5. stg_products
CREATE OR REPLACE VIEW staging.stg_products AS
SELECT product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    ((product_length_cm * product_height_cm) * product_width_cm) AS product_volume_cm3,
    quality_status,
    quality_issue_count,
    quality_issues
   FROM raw.products;

-- 6. stg_category_translation
CREATE OR REPLACE VIEW staging.stg_category_translation AS
SELECT TRIM(BOTH FROM product_category_name) AS product_category_name,
    TRIM(BOTH FROM product_category_name_english) AS category_name_english,
    quality_status,
    quality_issue_count,
    quality_issues
   FROM raw.category_translation;

-- 7. stg_sellers
CREATE OR REPLACE VIEW staging.stg_sellers AS
SELECT seller_id,
    seller_zip_code_prefix,
    lower(TRIM(BOTH FROM seller_city)) AS seller_city,
    upper(TRIM(BOTH FROM seller_state)) AS seller_state,
    quality_status,
    quality_issue_count,
    quality_issues
   FROM raw.sellers;

-- 8. stg_reviews
CREATE OR REPLACE VIEW staging.stg_reviews AS
SELECT review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp,
    (review_creation_date)::date AS review_date,
        CASE
            WHEN ((review_comment_message IS NOT NULL) AND (TRIM(BOTH FROM review_comment_message) <> ''::text)) THEN true
            ELSE false
        END AS has_comment,
        CASE
            WHEN (review_score = ANY (ARRAY[1, 2])) THEN 'negative'::text
            WHEN (review_score = 3) THEN 'neutral'::text
            WHEN (review_score = ANY (ARRAY[4, 5])) THEN 'positive'::text
            ELSE 'unknown'::text
        END AS review_sentiment,
    quality_status,
    quality_issue_count,
    quality_issues
   FROM raw.reviews;

-- 9. stg_geolocation
CREATE OR REPLACE VIEW staging.stg_geolocation AS
SELECT geolocation_row_id,
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    lower(TRIM(BOTH FROM geolocation_city)) AS geolocation_city,
    upper(TRIM(BOTH FROM geolocation_state)) AS geolocation_state,
    quality_status,
    quality_issue_count,
    quality_issues
   FROM raw.geolocation;

-- 10. geo_zip_reference
CREATE OR REPLACE VIEW staging.geo_zip_reference AS
SELECT geolocation_zip_code_prefix,
    avg(geolocation_lat) AS latitude,
    avg(geolocation_lng) AS longitude,
    count(*) AS observations_count
   FROM staging.stg_geolocation
  WHERE ((geolocation_zip_code_prefix IS NOT NULL) AND ((geolocation_lat >= ('-90'::integer)::numeric) AND (geolocation_lat <= (90)::numeric)) AND ((geolocation_lng >= ('-180'::integer)::numeric) AND (geolocation_lng <= (180)::numeric)))
  GROUP BY geolocation_zip_code_prefix;

COMMIT;
