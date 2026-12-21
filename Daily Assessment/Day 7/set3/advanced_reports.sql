USE RetailReturnsDB;

-- ============================================================
-- TASK 1: Ten Business Questions
-- ============================================================

-- Q1 (LEFT JOIN + GROUP BY + HAVING): Products with a return rate above 10%
SELECT p.product_name,
       p.category,
       SUM(s.qty_sold) AS total_sold,
       COALESCE(SUM(r.qty_returned), 0) AS total_returned,
       ROUND(COALESCE(SUM(r.qty_returned), 0) * 100.0 / SUM(s.qty_sold), 2) AS return_rate_pct
FROM products p
INNER JOIN sales s ON p.product_id = s.product_id
LEFT JOIN returns r ON s.sale_id = r.sale_id
GROUP BY p.product_id, p.product_name, p.category
HAVING (COALESCE(SUM(r.qty_returned), 0) * 100.0 / SUM(s.qty_sold)) > 10
ORDER BY return_rate_pct DESC;

-- Q2 (INNER JOIN + LEFT JOIN): Customers with returns but no refund
SELECT c.customer_id,
       c.customer_name,
       r.return_id,
       r.reason,
       r.return_date
FROM returns r
INNER JOIN sales s     ON r.sale_id     = s.sale_id
INNER JOIN customers c ON s.customer_id = c.customer_id
LEFT JOIN refunds rf   ON r.return_id   = rf.return_id
WHERE rf.refund_id IS NULL
ORDER BY r.return_id;

-- Q3 (INNER JOIN + GROUP BY): Stores with the highest refund value
SELECT st.store_name,
       st.region,
       COUNT(rf.refund_id) AS refund_count,
       ROUND(SUM(rf.refund_amount), 2) AS total_refund_value
FROM stores st
INNER JOIN sales s   ON st.store_id = s.store_id
INNER JOIN returns r ON s.sale_id   = r.sale_id
INNER JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
ORDER BY total_refund_value DESC;

-- Q4 (SELF JOIN): Employees and their managers
SELECT e.emp_id,
       e.emp_name AS employee_name,
       e.role_title,
       COALESCE(m.emp_name, 'Top Management') AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id
ORDER BY e.emp_id;

-- Q5 (LEFT JOIN): Products with zero returns
SELECT p.product_id,
       p.product_name,
       p.category
FROM products p
INNER JOIN sales s ON p.product_id = s.product_id
LEFT JOIN returns r ON s.sale_id = r.sale_id
WHERE r.return_id IS NULL
GROUP BY p.product_id, p.product_name, p.category;

-- Q6 (LEFT JOIN): Customers who have never returned any item
SELECT c.customer_id,
       c.customer_name,
       c.city
FROM customers c
LEFT JOIN sales s   ON c.customer_id = s.customer_id
LEFT JOIN returns r ON s.sale_id     = r.sale_id
GROUP BY c.customer_id, c.customer_name, c.city
HAVING COUNT(r.return_id) = 0;

-- Q7 (INNER JOIN + GROUP BY): Total refund amount by refund method
SELECT method,
       COUNT(refund_id) AS refund_count,
       ROUND(SUM(refund_amount), 2) AS total_refunded
FROM refunds
GROUP BY method
ORDER BY total_refunded DESC;

-- Q8 (INNER JOIN): Detailed return log with customer, product, store, and return reason
SELECT r.return_id,
       c.customer_name,
       p.product_name,
       st.store_name,
       r.qty_returned,
       r.reason
FROM returns r
INNER JOIN sales s     ON r.sale_id     = s.sale_id
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p  ON s.product_id  = p.product_id
INNER JOIN stores st   ON s.store_id    = st.store_id
ORDER BY r.return_date DESC;

-- Q9 (LEFT JOIN): Unlinked / manual goodwill refunds with no return_id
SELECT refund_id,
       refund_amount,
       refund_date,
       method
FROM refunds
WHERE return_id IS NULL;

-- Q10 (INNER JOIN + GROUP BY): Average refund value per product category
SELECT p.category,
       COUNT(rf.refund_id) AS refunds_count,
       ROUND(AVG(rf.refund_amount), 2) AS avg_refund_amount
FROM products p
INNER JOIN sales s    ON p.product_id = s.product_id
INNER JOIN returns r  ON s.sale_id    = r.sale_id
INNER JOIN refunds rf ON r.return_id  = rf.return_id
GROUP BY p.category
ORDER BY avg_refund_amount DESC;

-- ============================================================
-- TASK 2: IN / NOT IN and the NULL Pitfall Demonstration
-- ============================================================

-- 2A (IN): Returns that HAVE been refunded
SELECT return_id, reason, return_date
FROM returns
WHERE return_id IN (
    SELECT return_id FROM refunds WHERE return_id IS NOT NULL
);

-- 2B (NOT IN — NULL PITFALL DEMO):
-- Returns 0 rows because refunds contains a row where return_id IS NULL!
SELECT return_id, reason, return_date
FROM returns
WHERE return_id NOT IN (
    SELECT return_id FROM refunds
);

-- 2C (FIXED USING NOT EXISTS):
-- Safely ignores NULLs and returns the 2 unrefunded returns (5 and 6).
SELECT r.return_id, r.reason, r.return_date
FROM returns r
WHERE NOT EXISTS (
    SELECT 1
    FROM refunds rf
    WHERE rf.return_id = r.return_id
);

-- ============================================================
-- TASK 3: ANY and ALL (Comparing Store Refunds Within Region)
-- ============================================================

-- 3A (ANY): Stores whose total refunds are GREATER THAN ANY other store in the same region
SELECT st.store_name,
       st.region,
       SUM(rf.refund_amount) AS store_refund_total
FROM stores st
INNER JOIN sales s    ON st.store_id = s.store_id
INNER JOIN returns r  ON s.sale_id   = r.sale_id
INNER JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING SUM(rf.refund_amount) > ANY (
    SELECT SUM(rf2.refund_amount)
    FROM stores st2
    INNER JOIN sales s2    ON st2.store_id = s2.store_id
    INNER JOIN returns r2  ON s2.sale_id   = r2.sale_id
    INNER JOIN refunds rf2 ON r2.return_id = rf2.return_id
    WHERE st2.region = st.region
      AND st2.store_id <> st.store_id
    GROUP BY st2.store_id
);

-- 3B (ALL): Stores whose total refunds are GREATER THAN OR EQUAL TO ALL other stores in the same region
SELECT st.store_name,
       st.region,
       SUM(rf.refund_amount) AS store_refund_total
FROM stores st
INNER JOIN sales s    ON st.store_id = s.store_id
INNER JOIN returns r  ON s.sale_id   = r.sale_id
INNER JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING SUM(rf.refund_amount) >= ALL (
    SELECT SUM(rf2.refund_amount)
    FROM stores st2
    INNER JOIN sales s2    ON st2.store_id = s2.store_id
    INNER JOIN returns r2  ON s2.sale_id   = r2.sale_id
    INNER JOIN refunds rf2 ON r2.return_id = rf2.return_id
    WHERE st2.region = st.region
    GROUP BY st2.store_id
);

-- ============================================================
-- TASK 4: Two Nested Subqueries
-- ============================================================

-- Nested 1: Products whose total refund value exceeds the average total refund value per product
SELECT p.product_name,
       SUM(rf.refund_amount) AS product_refund_total
FROM products p
INNER JOIN sales s    ON p.product_id = s.product_id
INNER JOIN returns r  ON s.sale_id    = r.sale_id
INNER JOIN refunds rf ON r.return_id  = rf.return_id
GROUP BY p.product_id, p.product_name
HAVING SUM(rf.refund_amount) > (
    SELECT AVG(prod_total)
    FROM (
        SELECT SUM(rf2.refund_amount) AS prod_total
        FROM sales s2
        INNER JOIN returns r2  ON s2.sale_id   = r2.sale_id
        INNER JOIN refunds rf2 ON r2.return_id = rf2.return_id
        GROUP BY s2.product_id
    ) AS pt
);

-- Nested 2: Customers who received a refund greater than the single average refund amount
--           from the store with the highest overall refund total
SELECT DISTINCT c.customer_name,
       st.store_name,
       rf.refund_amount
FROM refunds rf
INNER JOIN returns r   ON rf.return_id  = r.return_id
INNER JOIN sales s     ON r.sale_id     = s.sale_id
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN stores st   ON s.store_id    = st.store_id
WHERE s.store_id = (
    SELECT store_id
    FROM (
        SELECT s2.store_id, SUM(rf2.refund_amount) AS tot
        FROM sales s2
        INNER JOIN returns r2  ON s2.sale_id   = r2.sale_id
        INNER JOIN refunds rf2 ON r2.return_id = rf2.return_id
        GROUP BY s2.store_id
        ORDER BY tot DESC
        LIMIT 1
    ) AS top_store
);