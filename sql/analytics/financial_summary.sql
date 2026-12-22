-- Read-only analytics; definitions: docs/ANALYTICS.md
WITH reconciled AS (WITH items AS (SELECT order_id,count(*) AS items,sum(total_item_value) AS item_total_brl
FROM marts.fact_order_items GROUP BY order_id),
payments AS (SELECT order_id,count(*) AS payments,sum(payment_value) AS paid_brl
FROM marts.fact_payments GROUP BY order_id)
SELECT o.order_id,coalesce(i.items,0) AS items,coalesce(p.payments,0) AS payments,
i.item_total_brl,p.paid_brl,p.paid_brl-i.item_total_brl AS difference_brl,
CASE WHEN i.items IS NULL THEN 'no_items' WHEN p.payments IS NULL THEN 'no_payments'
WHEN i.item_total_brl IS NULL OR p.paid_brl IS NULL THEN 'unknown_amount'
WHEN p.paid_brl=i.item_total_brl THEN 'equal'
WHEN p.paid_brl>i.item_total_brl THEN 'overpaid' ELSE 'underpaid' END AS reconciliation_status
FROM marts.fact_orders o LEFT JOIN items i USING(order_id) LEFT JOIN payments p USING(order_id))
SELECT count(*) AS orders,
count(*) FILTER(WHERE items>0 AND payments>0 AND difference_brl IS NOT NULL) AS comparable_orders,
count(*) FILTER(WHERE reconciliation_status='equal') AS equal_orders,
count(*) FILTER(WHERE reconciliation_status='overpaid') AS overpaid_orders,
count(*) FILTER(WHERE reconciliation_status='underpaid') AS underpaid_orders,
count(*) FILTER(WHERE items=0) AS orders_without_items,
count(*) FILTER(WHERE payments=0) AS orders_without_payments,
count(*) FILTER(WHERE reconciliation_status='unknown_amount') AS unknown_amount_orders,
sum(difference_brl) AS comparable_difference_brl,
(SELECT sum(payment_value) FROM marts.fact_payments)-
(SELECT sum(total_item_value) FROM marts.fact_order_items) AS global_difference_brl
FROM reconciled;
