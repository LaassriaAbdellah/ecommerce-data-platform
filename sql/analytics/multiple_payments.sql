-- Read-only analytics; definitions: docs/ANALYTICS.md
WITH p AS (SELECT order_id,count(*) AS payments,sum(payment_value) AS paid_brl
FROM marts.fact_payments GROUP BY order_id)
SELECT payments,count(*) AS orders,sum(paid_brl) AS recorded_payments_brl
FROM p GROUP BY payments ORDER BY payments;
