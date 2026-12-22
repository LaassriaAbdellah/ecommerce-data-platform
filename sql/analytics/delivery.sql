-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT count(*) AS delivered_orders,count(delivery_days) AS delivery_days_denominator,
avg(delivery_days) AS average_delivery_days,count(delivery_delay_days) AS late_rate_denominator,
count(*) FILTER(WHERE delivery_delay_days>0) AS late_orders,
100.0*count(*) FILTER(WHERE delivery_delay_days>0)/nullif(count(delivery_delay_days),0) AS late_rate_pct,
avg(delivery_delay_days) FILTER(WHERE delivery_delay_days>0) AS average_positive_delay_days
FROM marts.fact_orders WHERE order_status='delivered';
