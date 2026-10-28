
-- 1. SELLERS
CREATE TABLE IF NOT EXISTS raw.sellers (
    seller_id VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city TEXT,
    seller_state TEXT,
    quality_issue_count INTEGER NOT NULL
        CHECK (quality_issue_count >= 0),
    quality_status TEXT NOT NULL
        CHECK (quality_status IN ('valid', 'review')),
    quality_issues JSONB NOT NULL
);

-- 2. ORDER ITEMS
CREATE TABLE IF NOT EXISTS raw.order_items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id INTEGER NOT NULL,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    shipping_limit_date TIMESTAMP,
    price NUMERIC,
    freight_value NUMERIC,
    quality_issue_count INTEGER NOT NULL
        CHECK (quality_issue_count >= 0),
    quality_status TEXT NOT NULL
        CHECK (quality_status IN ('valid', 'review')),
    quality_issues JSONB NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
);

-- 3. PAYMENTS
CREATE TABLE IF NOT EXISTS raw.payments (
    order_id VARCHAR(32) NOT NULL,
    payment_sequential INTEGER NOT NULL,
    payment_type TEXT,
    payment_installments INTEGER,
    payment_value NUMERIC,
    quality_issue_count INTEGER NOT NULL
        CHECK (quality_issue_count >= 0),
    quality_status TEXT NOT NULL
        CHECK (quality_status IN ('valid', 'review')),
    quality_issues JSONB NOT NULL,
    PRIMARY KEY (order_id, payment_sequential)
);

-- 4. REVIEWS
CREATE TABLE IF NOT EXISTS raw.reviews (
    review_id VARCHAR(32) NOT NULL,
    order_id VARCHAR(32) NOT NULL,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,
    quality_issue_count INTEGER NOT NULL
        CHECK (quality_issue_count >= 0),
    quality_status TEXT NOT NULL
        CHECK (quality_status IN ('valid', 'review')),
    quality_issues JSONB NOT NULL,
    PRIMARY KEY (review_id, order_id)
);

-- 5. CATEGORY TRANSLATION
CREATE TABLE IF NOT EXISTS raw.category_translation (
    product_category_name TEXT PRIMARY KEY,
    product_category_name_english TEXT,
    quality_issue_count INTEGER NOT NULL
        CHECK (quality_issue_count >= 0),
    quality_status TEXT NOT NULL
        CHECK (quality_status IN ('valid', 'review')),
    quality_issues JSONB NOT NULL
);

-- 6. GEOLOCATION
CREATE TABLE IF NOT EXISTS raw.geolocation (
    geolocation_row_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat NUMERIC,
    geolocation_lng NUMERIC,
    geolocation_city TEXT,
    geolocation_state TEXT,
    quality_issue_count INTEGER NOT NULL
        CHECK (quality_issue_count >= 0),
    quality_status TEXT NOT NULL
        CHECK (quality_status IN ('valid', 'review')),
    quality_issues JSONB NOT NULL
);
