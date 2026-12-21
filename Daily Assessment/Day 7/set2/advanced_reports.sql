USE BankLoanDB;

-- ============================================================
-- TASK 1: Ten Business Questions
-- ============================================================

-- Q1 (INNER JOIN): Loans overdue by more than 3 instalments
SELECT l.loan_id,
       c.full_name AS borrower,
       b.branch_name,
       l.loan_type,
       l.principal_amount,
       l.overdue_instalments
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN branches b  ON l.branch_id   = b.branch_id
WHERE l.overdue_instalments > 3
ORDER BY l.overdue_instalments DESC;

-- Q2 (INNER JOIN + GROUP BY + HAVING): Customers with loans in more than one branch
SELECT c.customer_id,
       c.full_name,
       COUNT(DISTINCT l.branch_id) AS branch_count,
       ROUND(SUM(l.principal_amount), 2) AS total_exposure
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

-- Q3 (SELF JOIN): Guarantors who are also borrowers
SELECT DISTINCT g.customer_id AS guarantor_id,
       g.full_name AS guarantor_name,
       b_loan.loan_type AS guarantor_own_loan
FROM loans l
INNER JOIN customers g ON l.guarantor_id = g.customer_id
INNER JOIN loans b_loan ON g.customer_id = b_loan.customer_id
ORDER BY g.customer_id;

-- Q4 (LEFT JOIN): Branches with no loans
SELECT b.branch_id,
       b.branch_name,
       b.city
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;

-- Q5 (LEFT JOIN): Customers who have never taken a loan
SELECT c.customer_id,
       c.full_name,
       c.city
FROM customers c
LEFT JOIN loans l ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL;

-- Q6 (INNER JOIN + LEFT JOIN): Loans with their total repaid amount (including 0)
SELECT l.loan_id,
       c.full_name AS borrower,
       l.principal_amount,
       COALESCE(SUM(r.amount_paid), 0.00) AS total_repaid
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
LEFT JOIN repayments r ON l.loan_id = r.loan_id
GROUP BY l.loan_id, c.full_name, l.principal_amount
ORDER BY l.loan_id;

-- Q7 (INNER JOIN + GROUP BY): Total loan exposure and loan count per branch
SELECT b.branch_name,
       COUNT(l.loan_id) AS total_loans,
       ROUND(SUM(l.principal_amount), 2) AS total_principal
FROM branches b
INNER JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY total_principal DESC;

-- Q8 (SELF-REFERENCE JOIN): Each loan with its borrower and guarantor names
SELECT l.loan_id,
       b_cust.full_name AS borrower_name,
       COALESCE(g_cust.full_name, 'None') AS guarantor_name,
       l.loan_type,
       l.principal_amount
FROM loans l
INNER JOIN customers b_cust ON l.customer_id  = b_cust.customer_id
LEFT JOIN  customers g_cust ON l.guarantor_id = g_cust.customer_id
ORDER BY l.loan_id;

-- Q9 (LEFT JOIN): Loans with zero repayment records
SELECT l.loan_id,
       c.full_name AS borrower,
       l.loan_type,
       l.principal_amount
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
LEFT JOIN repayments r ON l.loan_id = r.loan_id
WHERE r.repayment_id IS NULL;

-- Q10 (INNER JOIN + GROUP BY): Average credit score per loan type
SELECT l.loan_type,
       COUNT(l.loan_id) AS loan_count,
       ROUND(AVG(c.credit_score), 1) AS avg_credit_score
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
GROUP BY l.loan_type
ORDER BY avg_credit_score DESC;

-- ============================================================
-- TASK 2: Correlated & Uncorrelated Subqueries
-- (Customers whose total loan exposure exceeds the branch average)
-- ============================================================

-- 2A (Correlated Subquery): Compare each customer's loan exposure against their branch's average loan amount
SELECT c.customer_id,
       c.full_name,
       b.branch_name,
       l.principal_amount
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN branches b  ON l.branch_id   = b.branch_id
WHERE l.principal_amount > (
    SELECT AVG(l2.principal_amount)
    FROM loans l2
    WHERE l2.branch_id = l.branch_id
)
ORDER BY b.branch_name, l.principal_amount DESC;

-- 2B (Uncorrelated Subquery): Customers whose total loan exposure exceeds the bank-wide average loan amount
SELECT c.customer_id,
       c.full_name,
       ROUND(SUM(l.principal_amount), 2) AS total_exposure
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.full_name
HAVING SUM(l.principal_amount) > (
    SELECT AVG(principal_amount) FROM loans
)
ORDER BY total_exposure DESC;

-- ============================================================
-- TASK 3: EXISTS & NOT EXISTS
-- (Customers with a loan, but NO repayment in the last 60 days as of 2026-12-21)
-- ============================================================
SELECT c.customer_id,
       c.full_name,
       c.city
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM loans l
    INNER JOIN repayments r ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
      AND r.payment_date >= DATE_SUB('2026-12-21', INTERVAL 60 DAY)
);


-- ============================================================
-- TASK 4: Nested Subquery
-- (Branches whose highest loan > bank-wide average of branch maximums)
-- ============================================================
SELECT b.branch_name,
       MAX(l.principal_amount) AS highest_loan
FROM branches b
INNER JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.principal_amount) > (
    SELECT AVG(branch_max)
    FROM (
        SELECT MAX(principal_amount) AS branch_max
        FROM loans
        GROUP BY branch_id
    ) AS bm
);