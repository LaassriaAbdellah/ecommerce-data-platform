-- Read-only analytics; definitions: docs/ANALYTICS.md
WITH bounds AS (SELECT min(purchase_date) AS lo,max(purchase_date) AS hi FROM marts.fact_orders),
calendar AS (SELECT DISTINCT date_trunc('quarter',date_id)::date AS period_start
FROM marts.dim_date CROSS JOIN bounds WHERE date_id BETWEEN lo AND hi)
SELECT c.period_start,count(o.order_id) AS orders,count(o.order_total) AS basket_denominator,
CASE WHEN count(o.order_id)=0 THEN 0::numeric ELSE sum(o.order_total) END AS gross_order_value_brl,
avg(o.order_total) AS average_basket_brl,
(c.period_start>date_trunc('quarter',b.lo)::date AND c.period_start<date_trunc('quarter',b.hi)::date) AS interior_period
FROM calendar c CROSS JOIN bounds b LEFT JOIN marts.fact_orders o
ON date_trunc('quarter',o.purchase_date)::date=c.period_start
GROUP BY c.period_start,b.lo,b.hi ORDER BY c.period_start;
