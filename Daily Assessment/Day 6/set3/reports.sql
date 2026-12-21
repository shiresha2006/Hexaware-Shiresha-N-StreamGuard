USE TelecomDB;

-- ============================================================
-- TASK 1: Eight Reporting Queries
-- ============================================================

-- Q1: Total call minutes per plan
SELECT pl.plan_name,
       COUNT(DISTINCT s.subscriber_id) AS active_subscribers,
       SUM(cr.duration_mins) AS total_call_minutes
FROM plans pl
JOIN subscribers s   ON pl.plan_id = s.plan_id
JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY pl.plan_id, pl.plan_name
ORDER BY total_call_minutes DESC;

-- Q2: Subscribers exceeding their data limit
SELECT s.subscriber_id,
       s.full_name,
       pl.plan_name,
       pl.data_limit_gb,
       SUM(cr.data_used_gb) AS total_data_used_gb,
       ROUND(SUM(cr.data_used_gb) - pl.data_limit_gb, 2) AS overage_gb
FROM subscribers s
JOIN plans pl        ON s.plan_id = pl.plan_id
JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.full_name, pl.plan_name, pl.data_limit_gb
HAVING SUM(cr.data_used_gb) > pl.data_limit_gb
ORDER BY overage_gb DESC;

-- Q3: Month-wise revenue
SELECT billing_month,
       COUNT(invoice_id) AS invoice_count,
       ROUND(SUM(amount), 2) AS monthly_revenue
FROM invoices
GROUP BY billing_month
ORDER BY billing_month;

-- Q4: Invoices overdue by more than 15 days (as of 2026-12-21)
SELECT i.invoice_id,
       s.full_name,
       i.billing_month,
       i.due_date,
       i.amount,
       DATEDIFF('2026-12-21', i.due_date) AS days_overdue
FROM invoices i
JOIN subscribers s ON i.subscriber_id = s.subscriber_id
WHERE i.status <> 'Paid'
  AND i.due_date < DATE_SUB('2026-12-21', INTERVAL 15 DAY)
ORDER BY days_overdue DESC;


-- Q5: Subscribers with no usage (LEFT JOIN)
SELECT s.subscriber_id,
       s.full_name,
       s.circle,
       pl.plan_name,
       s.join_date
FROM subscribers s
JOIN plans pl ON s.plan_id = pl.plan_id
LEFT JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
WHERE cr.record_id IS NULL;

-- Q6: Average revenue per user (ARPU) by circle
SELECT s.circle,
       COUNT(DISTINCT s.subscriber_id) AS total_subscribers,
       ROUND(COALESCE(SUM(i.amount), 0), 2) AS total_revenue,
       ROUND(COALESCE(SUM(i.amount), 0) / COUNT(DISTINCT s.subscriber_id), 2) AS arpu
FROM subscribers s
LEFT JOIN invoices i ON s.subscriber_id = i.subscriber_id
GROUP BY s.circle
ORDER BY arpu DESC;

-- Q7: Plan popularity
SELECT pl.plan_name,
       pl.monthly_fee,
       COUNT(s.subscriber_id) AS subscriber_count
FROM plans pl
LEFT JOIN subscribers s ON pl.plan_id = s.plan_id
GROUP BY pl.plan_id, pl.plan_name, pl.monthly_fee
ORDER BY subscriber_count DESC, pl.monthly_fee ASC;

-- Q8: Top-10 data consumers
SELECT s.subscriber_id,
       s.full_name,
       pl.plan_name,
       ROUND(SUM(cr.data_used_gb), 2) AS total_data_gb
FROM subscribers s
JOIN plans pl        ON s.plan_id = pl.plan_id
JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.full_name, pl.plan_name
ORDER BY total_data_gb DESC
LIMIT 10;


-- ============================================================
-- TASK 2: Format Invoice Numbers & Due-Date Status
-- ============================================================
SELECT CONCAT('INV-', REPLACE(i.billing_month, '-', ''), '-', LPAD(i.invoice_id, 4, '0')) AS formatted_invoice_no,
       UPPER(s.full_name) AS subscriber_name,
       i.due_date,
       i.status,
       CASE
           WHEN i.status = 'Paid' THEN 'Paid'
           WHEN i.due_date < '2026-12-21' THEN CONCAT('Overdue by ', DATEDIFF('2026-12-21', i.due_date), ' days')
           ELSE CONCAT('Due in ', DATEDIFF(i.due_date, '2026-12-21'), ' days')
       END AS due_date_status
FROM invoices i
JOIN subscribers s ON i.subscriber_id = s.subscriber_id
ORDER BY i.invoice_id;


-- ============================================================
-- TASK 3: Effect of NULL on SUM and AVG (Missing Usage Rows)
-- ============================================================
SELECT COUNT(*) AS total_joined_rows,
       COUNT(cr.duration_mins) AS non_null_usage_rows,
       SUM(cr.duration_mins) AS total_minutes_sum,
       ROUND(AVG(cr.duration_mins), 2) AS avg_ignoring_nulls,
       ROUND(AVG(COALESCE(cr.duration_mins, 0)), 2) AS avg_treating_null_as_zero
FROM subscribers s
LEFT JOIN call_records cr ON s.subscriber_id = cr.subscriber_id;