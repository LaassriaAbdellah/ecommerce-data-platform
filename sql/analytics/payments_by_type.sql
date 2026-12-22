-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT payment_type,count(*) AS payments,count(DISTINCT order_id) AS orders,
sum(payment_value) AS recorded_payments_brl FROM marts.fact_payments
GROUP BY payment_type ORDER BY recorded_payments_brl DESC NULLS LAST,payment_type;
