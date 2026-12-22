-- Read-only analytics; definitions: docs/ANALYTICS.md
WITH bounds AS (SELECT date_trunc('month',min(purchase_date))::date AS first_month,
date_trunc('month',max(purchase_date))::date AS last_month FROM marts.fact_orders),
calendar AS (SELECT DISTINCT date_trunc('month',date_id)::date AS month
FROM marts.dim_date CROSS JOIN bounds
WHERE date_id>=first_month AND date_id<last_month+interval '1 month'),
amounts AS (SELECT date_trunc('month',purchase_date)::date AS month,
count(*) AS orders,count(order_total) AS basket_denominator,
sum(order_total) AS gross_order_value_brl,avg(order_total) AS average_basket_brl
FROM marts.fact_orders GROUP BY 1),
series AS (SELECT c.month,coalesce(a.orders,0) AS orders,coalesce(a.basket_denominator,0) AS basket_denominator,
CASE WHEN a.orders IS NULL THEN 0::numeric ELSE a.gross_order_value_brl END AS gross_order_value_brl,
a.average_basket_brl,(c.month>b.first_month AND c.month<b.last_month) AS interior_month
FROM calendar c CROSS JOIN bounds b LEFT JOIN amounts a USING(month)),
previous AS (SELECT *,lag(gross_order_value_brl) OVER(ORDER BY month) AS previous_value_brl,
lag(interior_month) OVER(ORDER BY month) AS previous_interior_month FROM series)
SELECT *,CASE WHEN interior_month AND previous_interior_month AND previous_value_brl>0
THEN 100.0*(gross_order_value_brl-previous_value_brl)/previous_value_brl END AS growth_pct
FROM previous ORDER BY month;
