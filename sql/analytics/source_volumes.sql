-- Explicit historical snapshot expectations, not a universal Olist contract.
SELECT 'orders' AS dataset, 99441 AS expected_rows, count(*) AS actual_rows FROM raw.orders
UNION ALL SELECT 'customers',99441,count(*) FROM raw.customers
UNION ALL SELECT 'products',32951,count(*) FROM raw.products
UNION ALL SELECT 'sellers',3095,count(*) FROM raw.sellers
UNION ALL SELECT 'order_items',112650,count(*) FROM raw.order_items
UNION ALL SELECT 'payments',103886,count(*) FROM raw.payments
UNION ALL SELECT 'reviews',99224,count(*) FROM raw.reviews
UNION ALL SELECT 'category_translation',71,count(*) FROM raw.category_translation
UNION ALL SELECT 'geolocation',1000163,count(*) FROM raw.geolocation
ORDER BY dataset;
