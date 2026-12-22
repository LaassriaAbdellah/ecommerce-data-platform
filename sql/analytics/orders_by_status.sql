-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT order_status,count(*) AS orders,sum(order_total) AS gross_order_value_brl
FROM marts.fact_orders GROUP BY order_status ORDER BY orders DESC,order_status;
