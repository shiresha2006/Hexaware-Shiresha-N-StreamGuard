DROP DATABASE IF EXISTS RetailReturnsDB;
CREATE DATABASE RetailReturnsDB;
USE RetailReturnsDB;

CREATE TABLE stores (
    store_id   INT AUTO_INCREMENT PRIMARY KEY,
    store_name VARCHAR(80) NOT NULL UNIQUE,
    region     VARCHAR(40) NOT NULL,
    city       VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
    emp_id     INT AUTO_INCREMENT PRIMARY KEY,
    emp_name   VARCHAR(80) NOT NULL,
    role_title VARCHAR(50) NOT NULL,
    store_id   INT NOT NULL,
    manager_id INT NULL,
    FOREIGN KEY (store_id)   REFERENCES stores(store_id)   ON DELETE RESTRICT,
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id)  ON DELETE SET NULL
);

CREATE TABLE customers (
    customer_id   INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL,
    city          VARCHAR(50) NOT NULL
);

CREATE TABLE products (
    product_id   INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(80) NOT NULL UNIQUE,
    category     VARCHAR(50) NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE sales (
    sale_id     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL,
    store_id    INT NOT NULL,
    qty_sold    INT NOT NULL CHECK (qty_sold > 0),
    sale_date   DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT,
    FOREIGN KEY (product_id)  REFERENCES products(product_id)   ON DELETE RESTRICT,
    FOREIGN KEY (store_id)    REFERENCES stores(store_id)       ON DELETE RESTRICT
);

CREATE TABLE returns (
    return_id    INT AUTO_INCREMENT PRIMARY KEY,
    sale_id      INT NOT NULL,
    qty_returned INT NOT NULL CHECK (qty_returned > 0),
    return_date  DATE NOT NULL,
    reason       VARCHAR(100) NOT NULL,
    FOREIGN KEY (sale_id) REFERENCES sales(sale_id) ON DELETE CASCADE
);

CREATE TABLE refunds (
    refund_id     INT AUTO_INCREMENT PRIMARY KEY,
    return_id     INT NULL, -- NULL allowed to model manual goodwill refunds (used in NOT IN pitfall)
    refund_amount DECIMAL(10,2) NOT NULL CHECK (refund_amount > 0),
    refund_date   DATE NOT NULL,
    method        VARCHAR(30) NOT NULL,
    FOREIGN KEY (return_id) REFERENCES returns(return_id) ON DELETE SET NULL
);

INSERT INTO stores (store_name, region, city) VALUES
('T Nagar Flagship',   'South', 'Chennai'),
('Indiranagar Store',  'South', 'Bengaluru'),
('Jubilee Hills Mart', 'South', 'Hyderabad'),
('Bandra West Store',  'West',  'Mumbai'),
('Koregaon Park Hub',  'West',  'Pune');

INSERT INTO employees (emp_name, role_title, store_id, manager_id) VALUES
('Arvind Rao',    'Regional Director', 1, NULL),
('Meera Nair',    'Store Manager',     1, 1),
('Karthik Iyer',  'Store Manager',     2, 1),
('Sneha Reddy',   'Returns Associate', 1, 2),
('Rohan Deshmukh','Returns Associate', 2, 3);

INSERT INTO customers (customer_name, city) VALUES
('Ananya Verma',   'Chennai'),
('Vikram Menon',   'Bengaluru'),
('Priya Sharma',   'Hyderabad'),
('Divya Iyer',     'Mumbai'),
('Suresh Babu',    'Pune'),
('Kavya Das',      'Chennai'); -- No returns

INSERT INTO products (product_name, category, unit_price) VALUES
('Running Shoes',    'Footwear',    3000.00),
('Bluetooth Earbuds','Electronics', 2500.00),
('Winter Jacket',    'Apparel',     4000.00),
('Cotton Shirt',     'Apparel',     1200.00),
('Ceramic Mug Set',  'Home',         800.00);

INSERT INTO sales (customer_id, product_id, store_id, qty_sold, sale_date) VALUES
(1, 1, 1, 10, '2026-11-01'), -- Running Shoes: 10 sold
(2, 1, 2, 10, '2026-11-03'), -- Running Shoes: 10 sold (total 20)
(3, 2, 3, 20, '2026-11-05'), -- Earbuds: 20 sold
(4, 3, 4, 15, '2026-11-07'), -- Winter Jacket: 15 sold
(5, 4, 5, 25, '2026-11-10'), -- Cotton Shirt: 25 sold
(6, 5, 1, 20, '2026-11-12'), -- Mug Set: 20 sold (0 returns)
(1, 2, 1, 10, '2026-11-15'); -- Earbuds: 10 sold (total 30)

INSERT INTO returns (sale_id, qty_returned, return_date, reason) VALUES
(1, 3, '2026-11-08', 'Size mismatch'),       -- Running Shoes: 3/20 = 15% (>10%)
(2, 2, '2026-11-10', 'Sole defect'),         -- Running Shoes: +2 -> 5/20 = 25% (>10%)
(3, 4, '2026-11-12', 'Battery issue'),       -- Earbuds: 4/30 = 13.33% (>10%)
(4, 2, '2026-11-14', 'Damaged zipper'),      -- Winter Jacket: 2/15 = 13.33% (>10%)
(5, 1, '2026-11-18', 'Color faded'),         -- Cotton Shirt: 1/25 = 4%
(7, 1, '2026-11-22', 'Missing ear tip');     -- Earbuds: +1 -> 5/30 = 16.67% (>10%)

INSERT INTO refunds (return_id, refund_amount, refund_date, method) VALUES
(1, 9000.00,  '2026-11-10', 'Card'),
(2, 6000.00,  '2026-11-12', 'UPI'),
(3, 10000.00, '2026-11-15', 'NetBanking'),
(4, 8000.00,  '2026-11-16', 'Card'),
(NULL, 500.00,'2026-11-20', 'Store Credit'); -- Manual goodwill refund (return_id IS NULL)
-- Note: Returns 5 (Suresh Babu) and 6 (Ananya Verma) have NO refund records.