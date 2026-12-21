USE LogisticsDB;

-- ============================================================
-- TASK 1: Ten Business Questions (INNER, LEFT, FULL, Self Joins)
-- ============================================================

-- Q1 (INNER JOIN): Shipments delayed by more than 2 days with carrier names
SELECT s.shipment_id,
       c.customer_name,
       cr.carrier_name,
       (s.actual_days - s.expected_days) AS delay_days
FROM shipments s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN carriers cr ON s.carrier_id  = cr.carrier_id
WHERE (s.actual_days - s.expected_days) > 2
ORDER BY delay_days DESC;

-- Q2 (LEFT JOIN): Hubs with no outbound shipments
SELECT h.hub_id,
       h.hub_name,
       h.region
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;

-- Q3 (SELF JOIN): Employees with their supervisors
SELECT e.emp_id,
       e.emp_name AS employee_name,
       e.role_title,
       COALESCE(m.emp_name, 'Top Management') AS supervisor_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id
ORDER BY e.emp_id;

-- Q4 (LEFT JOIN): Customers with no shipments
SELECT c.customer_id,
       c.customer_name,
       c.city
FROM customers c
LEFT JOIN shipments s ON c.customer_id = s.customer_id
WHERE s.shipment_id IS NULL;

-- Q5 (INNER JOIN - Multi-table): Full shipment route (origin hub -> destination hub)
SELECT s.shipment_id,
       oh.hub_name AS origin_hub,
       dh.hub_name AS dest_hub,
       cr.carrier_name,
       s.shipping_cost
FROM shipments s
INNER JOIN hubs oh     ON s.origin_hub_id = oh.hub_id
INNER JOIN hubs dh     ON s.dest_hub_id   = dh.hub_id
INNER JOIN carriers cr ON s.carrier_id    = cr.carrier_id
ORDER BY s.shipment_id;

-- Q6 (LEFT JOIN): Shipments with no delivery events logged yet
SELECT s.shipment_id,
       c.customer_name,
       s.ship_date
FROM shipments s
INNER JOIN customers c    ON s.customer_id = c.customer_id
LEFT JOIN delivery_events de ON s.shipment_id = de.shipment_id
WHERE de.event_id IS NULL
ORDER BY s.shipment_id;

-- Q7 (FULL OUTER JOIN emulated in MySQL via LEFT + UNION + RIGHT):
-- All hubs and all outbound shipments (including hubs with no outbound rows)
SELECT h.hub_id,
       h.hub_name,
       s.shipment_id,
       s.shipping_cost
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
UNION
SELECT h.hub_id,
       h.hub_name,
       s.shipment_id,
       s.shipping_cost
FROM hubs h
RIGHT JOIN shipments s ON h.hub_id = s.origin_hub_id;


-- Q8 (INNER JOIN + GROUP BY): Total outbound shipments and shipping cost per carrier
SELECT cr.carrier_name,
       COUNT(s.shipment_id) AS total_shipments,
       ROUND(SUM(s.shipping_cost), 2) AS total_cost
FROM carriers cr
INNER JOIN shipments s ON cr.carrier_id = s.carrier_id
GROUP BY cr.carrier_id, cr.carrier_name
ORDER BY total_cost DESC;

-- Q9 (LEFT JOIN + GROUP BY): Delivery event count per shipment (including 0)
SELECT s.shipment_id,
       cr.carrier_name,
       COUNT(de.event_id) AS event_count
FROM shipments s
INNER JOIN carriers cr       ON s.carrier_id  = cr.carrier_id
LEFT JOIN delivery_events de ON s.shipment_id = de.shipment_id
GROUP BY s.shipment_id, cr.carrier_name
ORDER BY s.shipment_id;

-- Q10 (INNER JOIN): Shipments handled by Air or Express carriers arriving at Delhi Hub
SELECT s.shipment_id,
       c.customer_name,
       cr.carrier_name,
       cr.service_tier,
       dh.hub_name AS dest_hub
FROM shipments s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN carriers cr ON s.carrier_id  = cr.carrier_id
INNER JOIN hubs dh     ON s.dest_hub_id = dh.hub_id
WHERE cr.service_tier IN ('Air', 'Express')
  AND dh.hub_name = 'Delhi Hub';

-- ============================================================
-- TASK 2: IN, EXISTS, ANY, and ALL Subqueries
-- ============================================================

-- 2A (NOT EXISTS - Relational Division): Customers who shipped to EVERY hub
SELECT c.customer_id,
       c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM shipments s
        WHERE s.customer_id = c.customer_id
          AND s.dest_hub_id = h.hub_id
    )
);

-- 2B (IN): Customers who have used an 'Air' tier carrier
SELECT customer_id, customer_name
FROM customers
WHERE customer_id IN (
    SELECT s.customer_id
    FROM shipments s
    JOIN carriers cr ON s.carrier_id = cr.carrier_id
    WHERE cr.service_tier = 'Air'
);

-- 2C (ANY): Shipments costing more than ANY shipment handled by SwiftFreight
SELECT shipment_id, carrier_id, shipping_cost
FROM shipments
WHERE shipping_cost > ANY (
    SELECT s2.shipping_cost
    FROM shipments s2
    JOIN carriers cr ON s2.carrier_id = cr.carrier_id
    WHERE cr.carrier_name = 'SwiftFreight'
)
ORDER BY shipping_cost DESC;

-- 2D (ALL): Carriers whose average delay is ABOVE the overall average delay
SELECT cr.carrier_name,
       ROUND(AVG(s.actual_days - s.expected_days), 2) AS avg_delay
FROM carriers cr
JOIN shipments s ON cr.carrier_id = s.carrier_id
GROUP BY cr.carrier_id, cr.carrier_name
HAVING AVG(s.actual_days - s.expected_days) > ALL (
    SELECT AVG(actual_days - expected_days) FROM shipments
);

-- ============================================================
-- TASK 3: Rewriting Two Subqueries as Joins
-- ============================================================

-- Rewrite of 2B (IN subquery -> INNER JOIN)
SELECT DISTINCT c.customer_id, c.customer_name
FROM customers c
INNER JOIN shipments s ON c.customer_id = s.customer_id
INNER JOIN carriers cr ON s.carrier_id  = cr.carrier_id
WHERE cr.service_tier = 'Air';

-- Rewrite of Q2/existence check (NOT EXISTS -> LEFT JOIN ... IS NULL)
SELECT h.hub_id, h.hub_name
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;

-- ============================================================
-- TASK 4: Nested Subquery – Second-Highest Shipping Cost per Origin Hub
-- ============================================================
SELECT h.hub_name AS origin_hub,
       MAX(s.shipping_cost) AS second_highest_cost
FROM shipments s
INNER JOIN hubs h ON s.origin_hub_id = h.hub_id
WHERE s.shipping_cost < (
    SELECT MAX(s2.shipping_cost)
    FROM shipments s2
    WHERE s2.origin_hub_id = s.origin_hub_id
)
GROUP BY h.hub_id, h.hub_name
ORDER BY h.hub_name;