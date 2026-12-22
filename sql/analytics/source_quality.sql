SELECT 'orders' AS dataset,quality_status,count(*) AS rows FROM raw.orders GROUP BY quality_status
UNION ALL
SELECT 'customers' AS dataset,quality_status,count(*) AS rows FROM raw.customers GROUP BY quality_status
UNION ALL
SELECT 'products' AS dataset,quality_status,count(*) AS rows FROM raw.products GROUP BY quality_status
UNION ALL
SELECT 'sellers' AS dataset,quality_status,count(*) AS rows FROM raw.sellers GROUP BY quality_status
UNION ALL
SELECT 'order_items' AS dataset,quality_status,count(*) AS rows FROM raw.order_items GROUP BY quality_status
UNION ALL
SELECT 'payments' AS dataset,quality_status,count(*) AS rows FROM raw.payments GROUP BY quality_status
UNION ALL
SELECT 'reviews' AS dataset,quality_status,count(*) AS rows FROM raw.reviews GROUP BY quality_status
UNION ALL
SELECT 'category_translation' AS dataset,quality_status,count(*) AS rows FROM raw.category_translation GROUP BY quality_status
UNION ALL
SELECT 'geolocation' AS dataset,quality_status,count(*) AS rows FROM raw.geolocation GROUP BY quality_status
ORDER BY dataset,quality_status;
