-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT count(*) AS total_orders, count(order_total) AS basket_denominator,
sum(order_total) AS gross_order_value_brl, avg(order_total) AS average_basket_brl,
(SELECT count(DISTINCT c.customer_unique_id) FROM marts.dim_customers c
 JOIN marts.fact_orders o ON o.customer_id=c.customer_id) AS distinct_customers,
(SELECT count(*) FROM marts.fact_order_items) AS ordered_items,
(SELECT sum(payment_value) FROM marts.fact_payments) AS recorded_payments_brl,
count(*) FILTER (WHERE order_status='delivered' AND delivery_delay_days IS NOT NULL) AS late_rate_denominator,
count(*) FILTER (WHERE order_status='delivered' AND delivery_delay_days>0) AS late_orders,
100.0*count(*) FILTER (WHERE order_status='delivered' AND delivery_delay_days>0)/
 nullif(count(*) FILTER (WHERE order_status='delivered' AND delivery_delay_days IS NOT NULL),0) AS late_rate_pct,
(SELECT count(*) FROM (SELECT order_id FROM marts.fact_payments GROUP BY order_id HAVING count(*)>1) p) AS multiple_payment_orders,
min(purchase_date) AS first_purchase_date, max(purchase_date) AS last_purchase_date
FROM marts.fact_orders;
