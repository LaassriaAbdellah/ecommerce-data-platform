-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT s.seller_state,count(DISTINCT s.seller_id) AS registered_sellers,
count(i.order_id) AS items,sum(i.price) AS item_amount_brl
FROM marts.dim_sellers s LEFT JOIN marts.fact_order_items i USING(seller_id)
GROUP BY s.seller_state ORDER BY item_amount_brl DESC NULLS LAST,s.seller_state;
