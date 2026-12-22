-- Technical failures must be zero. Business mismatches are in financial_summary.
SELECT 'raw_staging_count_orders'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.orders)-(SELECT count(*) FROM staging.stg_orders)))::bigint AS failures
UNION ALL
SELECT 'raw_staging_count_customers'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.customers)-(SELECT count(*) FROM staging.stg_customers)))::bigint AS failures
UNION ALL
SELECT 'raw_staging_count_products'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.products)-(SELECT count(*) FROM staging.stg_products)))::bigint AS failures
UNION ALL
SELECT 'raw_staging_count_sellers'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.sellers)-(SELECT count(*) FROM staging.stg_sellers)))::bigint AS failures
UNION ALL
SELECT 'raw_staging_count_order_items'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.order_items)-(SELECT count(*) FROM staging.stg_order_items)))::bigint AS failures
UNION ALL
SELECT 'raw_staging_count_payments'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.payments)-(SELECT count(*) FROM staging.stg_payments)))::bigint AS failures
UNION ALL
SELECT 'raw_staging_count_reviews'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.reviews)-(SELECT count(*) FROM staging.stg_reviews)))::bigint AS failures
UNION ALL
SELECT 'raw_staging_count_category_translation'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.category_translation)-(SELECT count(*) FROM staging.stg_category_translation)))::bigint AS failures
UNION ALL
SELECT 'raw_staging_count_geolocation'::text AS check_name, (SELECT abs((SELECT count(*) FROM raw.geolocation)-(SELECT count(*) FROM staging.stg_geolocation)))::bigint AS failures
UNION ALL
SELECT 'staging_marts_count_orders'::text AS check_name, (SELECT abs((SELECT count(*) FROM staging.stg_orders)-(SELECT count(*) FROM marts.fact_orders)))::bigint AS failures
UNION ALL
SELECT 'staging_marts_count_order_items'::text AS check_name, (SELECT abs((SELECT count(*) FROM staging.stg_order_items)-(SELECT count(*) FROM marts.fact_order_items)))::bigint AS failures
UNION ALL
SELECT 'staging_marts_count_payments'::text AS check_name, (SELECT abs((SELECT count(*) FROM staging.stg_payments)-(SELECT count(*) FROM marts.fact_payments)))::bigint AS failures
UNION ALL
SELECT 'staging_marts_count_customers'::text AS check_name, (SELECT abs((SELECT count(*) FROM staging.stg_customers)-(SELECT count(*) FROM marts.dim_customers)))::bigint AS failures
UNION ALL
SELECT 'staging_marts_count_products'::text AS check_name, (SELECT abs((SELECT count(*) FROM staging.stg_products)-(SELECT count(*) FROM marts.dim_products)))::bigint AS failures
UNION ALL
SELECT 'staging_marts_count_sellers'::text AS check_name, (SELECT abs((SELECT count(*) FROM staging.stg_sellers)-(SELECT count(*) FROM marts.dim_sellers)))::bigint AS failures
UNION ALL
SELECT 'unique_fact_orders'::text AS check_name, (SELECT count(*) FROM (SELECT order_id FROM marts.fact_orders GROUP BY order_id HAVING count(*)>1) duplicates)::bigint AS failures
UNION ALL
SELECT 'not_null_key_fact_orders'::text AS check_name, (SELECT count(*) FROM marts.fact_orders WHERE order_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'unique_fact_order_items'::text AS check_name, (SELECT count(*) FROM (SELECT order_id,order_item_id FROM marts.fact_order_items GROUP BY order_id,order_item_id HAVING count(*)>1) duplicates)::bigint AS failures
UNION ALL
SELECT 'not_null_key_fact_order_items'::text AS check_name, (SELECT count(*) FROM marts.fact_order_items WHERE order_id IS NULL OR order_item_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'unique_fact_payments'::text AS check_name, (SELECT count(*) FROM (SELECT order_id,payment_sequential FROM marts.fact_payments GROUP BY order_id,payment_sequential HAVING count(*)>1) duplicates)::bigint AS failures
UNION ALL
SELECT 'not_null_key_fact_payments'::text AS check_name, (SELECT count(*) FROM marts.fact_payments WHERE order_id IS NULL OR payment_sequential IS NULL)::bigint AS failures
UNION ALL
SELECT 'unique_dim_customers'::text AS check_name, (SELECT count(*) FROM (SELECT customer_id FROM marts.dim_customers GROUP BY customer_id HAVING count(*)>1) duplicates)::bigint AS failures
UNION ALL
SELECT 'not_null_key_dim_customers'::text AS check_name, (SELECT count(*) FROM marts.dim_customers WHERE customer_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'unique_dim_products'::text AS check_name, (SELECT count(*) FROM (SELECT product_id FROM marts.dim_products GROUP BY product_id HAVING count(*)>1) duplicates)::bigint AS failures
UNION ALL
SELECT 'not_null_key_dim_products'::text AS check_name, (SELECT count(*) FROM marts.dim_products WHERE product_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'unique_dim_sellers'::text AS check_name, (SELECT count(*) FROM (SELECT seller_id FROM marts.dim_sellers GROUP BY seller_id HAVING count(*)>1) duplicates)::bigint AS failures
UNION ALL
SELECT 'not_null_key_dim_sellers'::text AS check_name, (SELECT count(*) FROM marts.dim_sellers WHERE seller_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'unique_dim_date'::text AS check_name, (SELECT count(*) FROM (SELECT date_id FROM marts.dim_date GROUP BY date_id HAVING count(*)>1) duplicates)::bigint AS failures
UNION ALL
SELECT 'not_null_key_dim_date'::text AS check_name, (SELECT count(*) FROM marts.dim_date WHERE date_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'reference_fact_orders_customer_id'::text AS check_name, (SELECT count(*) FROM marts.fact_orders c LEFT JOIN marts.dim_customers p ON c.customer_id=p.customer_id WHERE c.customer_id IS NULL OR p.customer_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'reference_fact_order_items_order_id'::text AS check_name, (SELECT count(*) FROM marts.fact_order_items c LEFT JOIN marts.fact_orders p ON c.order_id=p.order_id WHERE c.order_id IS NULL OR p.order_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'reference_fact_order_items_product_id'::text AS check_name, (SELECT count(*) FROM marts.fact_order_items c LEFT JOIN marts.dim_products p ON c.product_id=p.product_id WHERE c.product_id IS NULL OR p.product_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'reference_fact_order_items_seller_id'::text AS check_name, (SELECT count(*) FROM marts.fact_order_items c LEFT JOIN marts.dim_sellers p ON c.seller_id=p.seller_id WHERE c.seller_id IS NULL OR p.seller_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'reference_fact_payments_order_id'::text AS check_name, (SELECT count(*) FROM marts.fact_payments c LEFT JOIN marts.fact_orders p ON c.order_id=p.order_id WHERE c.order_id IS NULL OR p.order_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'reference_fact_orders_purchase_date'::text AS check_name, (SELECT count(*) FROM marts.fact_orders c LEFT JOIN marts.dim_date p ON c.purchase_date=p.date_id WHERE c.purchase_date IS NULL OR p.date_id IS NULL)::bigint AS failures
UNION ALL
SELECT 'item_arithmetic'::text AS check_name, (SELECT count(*) FROM marts.fact_order_items WHERE total_item_value IS DISTINCT FROM price+freight_value)::bigint AS failures
UNION ALL
SELECT 'order_item_aggregates'::text AS check_name, (SELECT count(*) FROM marts.fact_orders o LEFT JOIN
(SELECT order_id,count(*) AS n,sum(price) AS price,sum(freight_value) AS freight,sum(total_item_value) AS total
FROM marts.fact_order_items GROUP BY order_id) i USING(order_id)
WHERE o.items_count IS DISTINCT FROM coalesce(i.n,0) OR o.products_amount IS DISTINCT FROM i.price
OR o.freight_amount IS DISTINCT FROM i.freight OR o.order_total IS DISTINCT FROM i.total)::bigint AS failures
UNION ALL
SELECT 'order_payment_aggregates'::text AS check_name, (SELECT count(*) FROM marts.fact_orders o LEFT JOIN
(SELECT order_id,sum(payment_value) AS total FROM marts.fact_payments GROUP BY order_id) p USING(order_id)
WHERE o.total_paid IS DISTINCT FROM p.total)::bigint AS failures
UNION ALL
SELECT 'fact_quality_orders'::text AS check_name, (SELECT count(*) FROM marts.fact_orders m FULL JOIN raw.orders r USING(order_id)
WHERE m.order_id IS NULL OR r.order_id IS NULL OR m.quality_status IS DISTINCT FROM r.quality_status)::bigint AS failures
UNION ALL
SELECT 'fact_quality_order_items'::text AS check_name, (SELECT count(*) FROM marts.fact_order_items m FULL JOIN raw.order_items r USING(order_id,order_item_id)
WHERE m.order_id IS NULL OR r.order_id IS NULL OR m.quality_status IS DISTINCT FROM r.quality_status)::bigint AS failures
UNION ALL
SELECT 'fact_quality_payments'::text AS check_name, (SELECT count(*) FROM marts.fact_payments m FULL JOIN raw.payments r USING(order_id,payment_sequential)
WHERE m.order_id IS NULL OR r.order_id IS NULL OR m.quality_status IS DISTINCT FROM r.quality_status)::bigint AS failures
UNION ALL
SELECT 'delivery_derivations'::text AS check_name, (SELECT count(*) FROM marts.fact_orders m JOIN staging.stg_orders s USING(order_id)
WHERE m.delivery_days IS DISTINCT FROM s.delivery_days OR m.delivery_delay_days IS DISTINCT FROM s.delivery_delay_days)::bigint AS failures
ORDER BY check_name;
