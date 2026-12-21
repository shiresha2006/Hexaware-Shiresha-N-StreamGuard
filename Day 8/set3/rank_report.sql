USE RetailInventoryDB;

-- ============================================================
-- TASK 2: Correlated Subquery
-- (Products whose stock is below the average for their category)
-- ============================================================
SELECT p.product_id,
       p.product_name,
       p.category,
       p.stock_qty,
       ROUND((
           SELECT AVG(p2.stock_qty)
           FROM products p2
           WHERE p2.category = p.category
       ), 2) AS category_avg_stock
FROM products p
WHERE p.stock_qty < (
    SELECT AVG(p2.stock_qty)
    FROM products p2
    WHERE p2.category = p.category
)
ORDER BY p.category, p.stock_qty;

-- ============================================================
-- TASK 3: CTE + ROW_NUMBER() PARTITION BY
-- (Top 3 products by total sales within each category)
-- ============================================================
WITH ProductSales AS (
    SELECT p.product_id,
           p.product_name,
           p.category,
           SUM(ms.sales_amount) AS total_sales
    FROM products p
    INNER JOIN monthly_sales ms ON p.product_id = ms.product_id
    GROUP BY p.product_id, p.product_name, p.category
),
RankedProducts AS (
    SELECT category,
           product_name,
           total_sales,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_sales DESC) AS sales_rank
    FROM ProductSales
)
SELECT category,
       sales_rank,
       product_name,
       total_sales
FROM RankedProducts
WHERE sales_rank <= 3
ORDER BY category, sales_rank;

-- ============================================================
-- TASK 4: LEAD / LAG
-- (Month-on-month change in sales for each product)
-- ============================================================
SELECT p.product_name,
       DATE_FORMAT(ms.sale_month, '%Y-%m') AS sale_month,
       ms.sales_amount AS current_month_sales,
       LAG(ms.sales_amount) OVER (
           PARTITION BY ms.product_id ORDER BY ms.sale_month
       ) AS prev_month_sales,
       ms.sales_amount - LAG(ms.sales_amount) OVER (
           PARTITION BY ms.product_id ORDER BY ms.sale_month
       ) AS mom_change,
       LEAD(ms.sales_amount) OVER (
           PARTITION BY ms.product_id ORDER BY ms.sale_month
       ) AS next_month_sales
FROM monthly_sales ms
INNER JOIN products p ON ms.product_id = p.product_id
ORDER BY p.product_name, ms.sale_month;
-- (SQL Server: replace DATE_FORMAT(ms.sale_month, '%Y-%m') with FORMAT(ms.sale_month, 'yyyy-MM'))