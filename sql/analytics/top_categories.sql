-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT * FROM (SELECT p.product_category_name,p.category_name_english,count(*) AS items,
sum(i.price) AS item_amount_brl FROM marts.fact_order_items i
JOIN marts.dim_products p USING(product_id)
GROUP BY p.product_category_name,p.category_name_english
ORDER BY item_amount_brl DESC NULLS LAST,p.product_category_name NULLS LAST) categories LIMIT 10;
