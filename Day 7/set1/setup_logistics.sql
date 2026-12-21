DROP DATABASE IF EXISTS LogisticsDB;
CREATE DATABASE LogisticsDB;
USE LogisticsDB;

CREATE TABLE hubs (
    hub_id   INT AUTO_INCREMENT PRIMARY KEY,
    hub_name VARCHAR(60) NOT NULL UNIQUE,
    region   VARCHAR(40) NOT NULL
);

CREATE TABLE carriers (
    carrier_id   INT AUTO_INCREMENT PRIMARY KEY,
    carrier_name VARCHAR(60) NOT NULL UNIQUE,
    service_tier VARCHAR(30) NOT NULL
);

CREATE TABLE customers (
    customer_id   INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL,
    city          VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
    emp_id     INT AUTO_INCREMENT PRIMARY KEY,
    emp_name   VARCHAR(80) NOT NULL,
    role_title VARCHAR(50) NOT NULL,
    hub_id     INT NOT NULL,
    manager_id INT NULL,
    FOREIGN KEY (hub_id) REFERENCES hubs(hub_id) ON DELETE RESTRICT,
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id) ON DELETE SET NULL
);

CREATE TABLE shipments (
    shipment_id   INT AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT NOT NULL,
    carrier_id    INT NOT NULL,
    origin_hub_id INT NOT NULL,
    dest_hub_id   INT NOT NULL,
    ship_date     DATE NOT NULL,
    expected_days INT NOT NULL CHECK (expected_days > 0),
    actual_days   INT NOT NULL CHECK (actual_days > 0),
    shipping_cost DECIMAL(10,2) NOT NULL CHECK (shipping_cost >= 0),
    FOREIGN KEY (customer_id)   REFERENCES customers(customer_id) ON DELETE RESTRICT,
    FOREIGN KEY (carrier_id)    REFERENCES carriers(carrier_id)   ON DELETE RESTRICT,
    FOREIGN KEY (origin_hub_id) REFERENCES hubs(hub_id)           ON DELETE RESTRICT,
    FOREIGN KEY (dest_hub_id)   REFERENCES hubs(hub_id)           ON DELETE RESTRICT
);

CREATE TABLE delivery_events (
    event_id    INT AUTO_INCREMENT PRIMARY KEY,
    shipment_id INT NOT NULL,
    event_time  DATETIME NOT NULL,
    status      VARCHAR(40) NOT NULL,
    location    VARCHAR(60) NOT NULL,
    FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id) ON DELETE CASCADE
);

INSERT INTO hubs (hub_name, region) VALUES
('Chennai Hub',   'South'),
('Bengaluru Hub', 'South'),
('Mumbai Hub',    'West'),
('Delhi Hub',     'North');
-- Note: Delhi Hub (4) has NO outbound shipments, but receives inbound shipments.

INSERT INTO carriers (carrier_name, service_tier) VALUES
('BlueDart Express', 'Air'),
('SwiftFreight',     'Surface'),
('MetroCargo',       'Express');

INSERT INTO customers (customer_name, city) VALUES
('Arjun Rao',    'Chennai'),
('Priya Sharma', 'Bengaluru'),
('Vikram Menon', 'Mumbai'),
('Divya Iyer',   'Kochi'); -- Has NO shipments

INSERT INTO employees (emp_name, role_title, hub_id, manager_id) VALUES
('Vikram Nair',  'VP Operations',      1, NULL),
('Priya Menon',  'Regional Lead',      1, 1),
('Karthik Iyer', 'Hub Supervisor',     2, 2),
('Sneha Reddy',  'Dispatch Executive', 3, 2);

INSERT INTO shipments (customer_id, carrier_id, origin_hub_id, dest_hub_id, ship_date, expected_days, actual_days, shipping_cost) VALUES
-- Customer 1 (Arjun) ships to ALL 4 destination hubs (1, 2, 3, 4)
(1, 1, 1, 1, '2026-12-01', 2, 6, 1500.00), -- delay 4
(1, 1, 1, 2, '2026-12-03', 3, 6, 1200.00), -- delay 3
(1, 2, 1, 3, '2026-12-05', 4, 4,  900.00), -- delay 0
(1, 3, 2, 4, '2026-12-06', 3, 6, 2000.00), -- delay 3
(2, 2, 2, 1, '2026-12-07', 2, 3, 1400.00), -- delay 1
(2, 3, 3, 2, '2026-12-09', 3, 5, 1800.00), -- delay 2
(3, 1, 3, 4, '2026-12-10', 3, 4, 1600.00), -- delay 1
(3, 2, 3, 1, '2026-12-12', 4, 4, 1100.00); -- delay 0

INSERT INTO delivery_events (shipment_id, event_time, status, location) VALUES
(1, '2026-12-01 09:00:00', 'Picked Up',        'Chennai Hub'),
(1, '2026-12-07 18:30:00', 'Delivered (Late)', 'Chennai Hub'),
(2, '2026-12-03 10:00:00', 'Picked Up',        'Chennai Hub'),
(2, '2026-12-09 16:15:00', 'Delivered (Late)', 'Bengaluru Hub'),
(3, '2026-12-05 08:30:00', 'Picked Up',        'Chennai Hub'),
(3, '2026-12-09 14:00:00', 'Delivered',        'Mumbai Hub'),
(4, '2026-12-06 11:00:00', 'Picked Up',        'Bengaluru Hub'),
(4, '2026-12-12 19:00:00', 'Delivered (Late)', 'Delhi Hub');