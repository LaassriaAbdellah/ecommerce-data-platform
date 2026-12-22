-- Informational source coverage. No automatic corrections or rejections.
SELECT 'orders_without_items' AS indicator, count(*) AS affected_rows FROM raw.orders o
WHERE NOT EXISTS(SELECT 1 FROM raw.order_items i WHERE i.order_id=o.order_id)
UNION ALL SELECT 'orders_without_payments',count(*) FROM raw.orders o
WHERE NOT EXISTS(SELECT 1 FROM raw.payments p WHERE p.order_id=o.order_id)
UNION ALL SELECT 'orders_without_reviews',count(*) FROM raw.orders o
WHERE NOT EXISTS(SELECT 1 FROM raw.reviews r WHERE r.order_id=o.order_id)
UNION ALL SELECT 'reviews_unknown_order',count(*) FROM raw.reviews r
WHERE NOT EXISTS(SELECT 1 FROM raw.orders o WHERE o.order_id=r.order_id)
UNION ALL SELECT 'products_without_category',count(*) FROM raw.products
WHERE product_category_name IS NULL OR btrim(product_category_name)=''
UNION ALL SELECT 'products_without_translation',count(*) FROM raw.products p
WHERE p.product_category_name IS NOT NULL AND btrim(p.product_category_name)<>''
AND NOT EXISTS(SELECT 1 FROM raw.category_translation t WHERE t.product_category_name=p.product_category_name)
UNION ALL SELECT 'unused_translations',count(*) FROM raw.category_translation t
WHERE NOT EXISTS(SELECT 1 FROM raw.products p WHERE p.product_category_name=t.product_category_name)
UNION ALL SELECT 'sellers_without_geolocation_prefix',count(*) FROM raw.sellers s
WHERE NOT EXISTS(SELECT 1 FROM raw.geolocation g WHERE g.geolocation_zip_code_prefix=s.seller_zip_code_prefix)
UNION ALL SELECT 'customers_without_geolocation_prefix',count(*) FROM raw.customers c
WHERE NOT EXISTS(SELECT 1 FROM raw.geolocation g WHERE g.geolocation_zip_code_prefix=c.customer_zip_code_prefix)
ORDER BY indicator;
