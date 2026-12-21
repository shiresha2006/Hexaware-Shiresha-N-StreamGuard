USE InsurancePolicyDB;

-- ============================================================
-- TASK 1: Eight Reporting Queries
-- ============================================================

-- Q1: Policies expiring in the next 30 days (from 2026-12-21)
SELECT p.policy_number,
       c.full_name,
       pr.product_name,
       p.end_date,
       DATEDIFF(p.end_date, '2026-12-21') AS days_to_expiry
FROM policies p
JOIN customers c  ON p.customer_id = c.customer_id
JOIN products pr  ON p.product_id  = pr.product_id
WHERE p.status = 'Active'
  AND p.end_date BETWEEN '2026-12-21' AND DATE_ADD('2026-12-21', INTERVAL 30 DAY)
ORDER BY p.end_date;
-- (SQL Server: DATEADD(DAY, 30, '2026-12-21') and DATEDIFF(DAY, '2026-12-21', p.end_date))

-- Q2: Premium collected per product
SELECT pr.product_name,
       COUNT(pm.premium_id) AS payments_count,
       ROUND(SUM(pm.amount), 2) AS total_premium
FROM products pr
JOIN policies p  ON pr.product_id = p.product_id
JOIN premiums pm ON p.policy_id   = pm.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY total_premium DESC;

-- Q3: Customers with more than one active policy (HAVING)
SELECT c.customer_id,
       c.full_name,
       COUNT(p.policy_id) AS active_policies
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
WHERE p.status = 'Active'
GROUP BY c.customer_id, c.full_name
HAVING COUNT(p.policy_id) > 1;

-- Q4: Claim ratio per product (total claims / total premiums * 100)
SELECT pr.product_name,
       ROUND(COALESCE(SUM(DISTINCT pm.amount), 0), 2) AS total_premium,
       ROUND(COALESCE((
           SELECT SUM(cl.claim_amount)
           FROM claims cl
           JOIN policies p2 ON cl.policy_id = p2.policy_id
           WHERE p2.product_id = pr.product_id
       ), 0), 2) AS total_claims,
       ROUND(
           COALESCE((
               SELECT SUM(cl.claim_amount)
               FROM claims cl
               JOIN policies p2 ON cl.policy_id = p2.policy_id
               WHERE p2.product_id = pr.product_id
           ), 0) * 100.0 / NULLIF(SUM(pm.amount), 0),
           2
       ) AS claim_ratio_pct
FROM products pr
JOIN policies p  ON pr.product_id = p.product_id
JOIN premiums pm ON p.policy_id   = pm.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY claim_ratio_pct DESC;

-- Q5: Policies without claims (LEFT JOIN)
SELECT p.policy_number,
       c.full_name,
       pr.product_name,
       p.status
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
JOIN products pr ON p.product_id  = pr.product_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL
ORDER BY p.policy_number;

-- Q6: Average premium by customer age band (CASE + DATEDIFF)
SELECT CASE
           WHEN FLOOR(DATEDIFF('2026-12-21', c.dob) / 365.25) < 30 THEN 'Under 30'
           WHEN FLOOR(DATEDIFF('2026-12-21', c.dob) / 365.25) BETWEEN 30 AND 44 THEN '30-44'
           WHEN FLOOR(DATEDIFF('2026-12-21', c.dob) / 365.25) BETWEEN 45 AND 59 THEN '45-59'
           ELSE '60+'
       END AS age_band,
       COUNT(pm.premium_id) AS policies_count,
       ROUND(AVG(pm.amount), 2) AS avg_premium
FROM customers c
JOIN policies p  ON c.customer_id = p.customer_id
JOIN premiums pm ON p.policy_id   = pm.policy_id
GROUP BY age_band
ORDER BY avg_premium DESC;

-- Q7: Monthly new policies
SELECT DATE_FORMAT(start_date, '%Y-%m') AS policy_month,
       COUNT(policy_id) AS new_policies
FROM policies
GROUP BY DATE_FORMAT(start_date, '%Y-%m')
ORDER BY policy_month;

-- Q8: Top-5 agents by premium collected
SELECT a.agent_name,
       a.branch,
       COUNT(pm.premium_id) AS policies_sold,
       ROUND(SUM(pm.amount), 2) AS total_premium
FROM agents a
JOIN policies p  ON a.agent_id  = p.agent_id
JOIN premiums pm ON p.policy_id = pm.policy_id
GROUP BY a.agent_id, a.agent_name, a.branch
ORDER BY total_premium DESC
LIMIT 5;
-- 

-- ============================================================
-- TASK 2: DATEADD, DATEDIFF, CASE & Masked Policy Numbers
-- ============================================================
SELECT CONCAT(LEFT(p.policy_number, 9), 'XXXX') AS masked_policy_number,
       UPPER(c.full_name) AS customer_name,
       DATEDIFF('2026-12-21', p.start_date) AS policy_age_days,
       DATE_ADD(p.end_date, INTERVAL 15 DAY) AS grace_period_end,
       CASE
           WHEN DATEDIFF('2026-12-21', p.start_date) < 90  THEN 'New (< 90 days)'
           WHEN DATEDIFF('2026-12-21', p.start_date) < 365 THEN 'Seasoned (90-364 days)'
           ELSE 'Mature (1+ year)'
       END AS policy_age_band
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
ORDER BY p.policy_id;