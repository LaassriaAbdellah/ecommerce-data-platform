-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT i.product_id,p.product_category_name,p.category_name_english,
count(*) AS items,sum(i.price) AS item_amount_brl
FROM marts.fact_order_items i JOIN marts.dim_products p USING(product_id)
GROUP BY i.product_id,p.product_category_name,p.category_name_english
ORDER BY item_amount_brl DESC NULLS LAST,i.product_id LIMIT 10;
