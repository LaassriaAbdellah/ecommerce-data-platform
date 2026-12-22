-- Read-only analytics; definitions: docs/ANALYTICS.md
SELECT * FROM (WITH items AS (SELECT order_id,count(*) AS items,sum(total_item_value) AS item_total_brl
FROM marts.fact_order_items GROUP BY order_id),
payments AS (SELECT order_id,count(*) AS payments,sum(payment_value) AS paid_brl
FROM marts.fact_payments GROUP BY order_id)
SELECT o.order_id,coalesce(i.items,0) AS items,coalesce(p.payments,0) AS payments,
i.item_total_brl,p.paid_brl,p.paid_brl-i.item_total_brl AS difference_brl,
CASE WHEN i.items IS NULL THEN 'no_items' WHEN p.payments IS NULL THEN 'no_payments'
WHEN i.item_total_brl IS NULL OR p.paid_brl IS NULL THEN 'unknown_amount'
WHEN p.paid_brl=i.item_total_brl THEN 'equal'
WHEN p.paid_brl>i.item_total_brl THEN 'overpaid' ELSE 'underpaid' END AS reconciliation_status
FROM marts.fact_orders o LEFT JOIN items i USING(order_id) LEFT JOIN payments p USING(order_id)) r
WHERE reconciliation_status<>'equal' ORDER BY reconciliation_status,order_id;
