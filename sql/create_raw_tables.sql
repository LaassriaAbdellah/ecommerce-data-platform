-- Catalog snapshot 2026-10-30. Existing tables are never replaced or loaded here.

-- psql -X -v ON_ERROR_STOP=1 -f sql/create_raw_tables.sql

BEGIN;

CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE IF NOT EXISTS raw.orders (
    "order_id" character varying(32) NOT NULL,
    "customer_id" character varying(32) NOT NULL,
    "order_status" text NOT NULL,
    "order_purchase_timestamp" timestamp without time zone,
    "order_approved_at" timestamp without time zone,
    "order_delivered_carrier_date" timestamp without time zone,
    "order_delivered_customer_date" timestamp without time zone,
    "order_estimated_delivery_date" timestamp without time zone,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "orders_pkey" PRIMARY KEY (order_id),
    CONSTRAINT "orders_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "orders_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

CREATE TABLE IF NOT EXISTS raw.customers (
    "customer_id" character varying(32) NOT NULL,
    "customer_unique_id" character varying(32),
    "customer_zip_code_prefix" integer,
    "customer_city" text,
    "customer_state" text,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "customers_pkey" PRIMARY KEY (customer_id),
    CONSTRAINT "customers_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "customers_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

CREATE TABLE IF NOT EXISTS raw.products (
    "product_id" character varying(32) NOT NULL,
    "product_category_name" text,
    "product_name_lenght" integer,
    "product_description_lenght" integer,
    "product_photos_qty" integer,
    "product_weight_g" numeric,
    "product_length_cm" numeric,
    "product_height_cm" numeric,
    "product_width_cm" numeric,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "products_pkey" PRIMARY KEY (product_id),
    CONSTRAINT "products_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "products_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

CREATE TABLE IF NOT EXISTS raw.sellers (
    "seller_id" character varying(32) NOT NULL,
    "seller_zip_code_prefix" integer,
    "seller_city" text,
    "seller_state" text,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "sellers_pkey" PRIMARY KEY (seller_id),
    CONSTRAINT "sellers_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "sellers_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

CREATE TABLE IF NOT EXISTS raw.order_items (
    "order_id" character varying(32) NOT NULL,
    "order_item_id" integer NOT NULL,
    "product_id" character varying(32),
    "seller_id" character varying(32),
    "shipping_limit_date" timestamp without time zone,
    "price" numeric,
    "freight_value" numeric,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "order_items_pkey" PRIMARY KEY (order_id, order_item_id),
    CONSTRAINT "order_items_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "order_items_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

CREATE TABLE IF NOT EXISTS raw.payments (
    "order_id" character varying(32) NOT NULL,
    "payment_sequential" integer NOT NULL,
    "payment_type" text,
    "payment_installments" integer,
    "payment_value" numeric,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "payments_pkey" PRIMARY KEY (order_id, payment_sequential),
    CONSTRAINT "payments_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "payments_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

CREATE TABLE IF NOT EXISTS raw.reviews (
    "review_id" character varying(32) NOT NULL,
    "order_id" character varying(32) NOT NULL,
    "review_score" integer,
    "review_comment_title" text,
    "review_comment_message" text,
    "review_creation_date" timestamp without time zone,
    "review_answer_timestamp" timestamp without time zone,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "reviews_pkey" PRIMARY KEY (review_id, order_id),
    CONSTRAINT "reviews_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "reviews_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

CREATE TABLE IF NOT EXISTS raw.category_translation (
    "product_category_name" text NOT NULL,
    "product_category_name_english" text,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "category_translation_pkey" PRIMARY KEY (product_category_name),
    CONSTRAINT "category_translation_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "category_translation_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

CREATE TABLE IF NOT EXISTS raw.geolocation (
    "geolocation_row_id" bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
    "geolocation_zip_code_prefix" integer,
    "geolocation_lat" numeric,
    "geolocation_lng" numeric,
    "geolocation_city" text,
    "geolocation_state" text,
    "quality_issue_count" integer NOT NULL,
    "quality_status" text NOT NULL,
    "quality_issues" jsonb NOT NULL,
    CONSTRAINT "geolocation_pkey" PRIMARY KEY (geolocation_row_id),
    CONSTRAINT "geolocation_quality_issue_count_check" CHECK ((quality_issue_count >= 0)),
    CONSTRAINT "geolocation_quality_status_check" CHECK ((quality_status = ANY (ARRAY['valid'::text, 'review'::text])))
);

COMMIT;
