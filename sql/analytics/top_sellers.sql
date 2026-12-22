-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT * FROM (SELECT i.seller_id,s.seller_state,count(*) AS items,count(DISTINCT i.order_id) AS orders,
sum(i.price) AS item_amount_brl FROM marts.fact_order_items i
JOIN marts.dim_sellers s USING(seller_id) GROUP BY i.seller_id,s.seller_state
ORDER BY item_amount_brl DESC NULLS LAST,i.seller_id) sellers LIMIT 10;
