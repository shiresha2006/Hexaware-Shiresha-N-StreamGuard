USE RetailSalesDB;

-- ============================================================
-- TASK 1: Eight Reporting Queries
-- ============================================================

-- Q1: Top-5 products by revenue
SELECT p.product_name,
       p.category,
       SUM(oi.quantity) AS total_units,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 5;


-- Q2: Month-wise sales
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;
-- (SQL Server: use FORMAT(o.order_date, 'yyyy-MM'))

-- Q3: Customers with more than three orders (HAVING)
SELECT c.customer_id,
       c.full_name,
       COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) > 3;

-- Q4: Average basket value per city
SELECT c.city,
       COUNT(DISTINCT ob.order_id) AS total_orders,
       ROUND(AVG(ob.order_total), 2) AS avg_basket_value
FROM customers c
JOIN (
    SELECT o.order_id,
           o.customer_id,
           SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id
) ob ON c.customer_id = ob.customer_id
GROUP BY c.city
ORDER BY avg_basket_value DESC;

-- Q5: Orders without payment (LEFT JOIN)
SELECT o.order_id,
       c.full_name,
       o.order_date,
       o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN payments pay ON o.order_id = pay.order_id
WHERE pay.payment_id IS NULL;

-- Q6: Customers with no orders
SELECT c.customer_id,
       c.full_name,
       c.city,
       c.signup_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q7: Product-category revenue share (%)
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue,
       ROUND(
           SUM(oi.quantity * oi.unit_price) * 100.0 /
           (SELECT SUM(quantity * unit_price) FROM order_items),
           2
       ) AS revenue_share_pct
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Q8: Day with the highest sales
SELECT o.order_date,
       COUNT(DISTINCT o.order_id) AS orders_count,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS daily_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY daily_sales DESC
LIMIT 1;


-- ============================================================
-- TASK 2: String, Date & Math Functions (Customer-Friendly View)
-- ============================================================
SELECT CONCAT(UPPER(c.full_name), ' (', UPPER(c.city), ')') AS customer_label,
       o.order_id,
       DATEDIFF('2026-12-21', o.order_date) AS days_since_order,
       CONCAT('INR ', FORMAT(ROUND(SUM(oi.quantity * oi.unit_price), 2), 2)) AS formatted_order_total
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.full_name, c.city, o.order_id, o.order_date
ORDER BY o.order_id;


-- ============================================================
-- TASK 3: NULL Behaviour in COUNT(*), COUNT(column), and AVG
-- ============================================================
SELECT COUNT(*) AS total_rows,
       COUNT(discount_amount) AS non_null_discounts,
       ROUND(AVG(discount_amount), 2) AS avg_ignoring_nulls,
       ROUND(AVG(COALESCE(discount_amount, 0)), 2) AS avg_treating_null_as_zero
FROM orders;