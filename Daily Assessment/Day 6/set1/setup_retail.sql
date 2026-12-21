DROP DATABASE IF EXISTS RetailSalesDB;
CREATE DATABASE RetailSalesDB;
USE RetailSalesDB;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    city        VARCHAR(60)  NOT NULL,
    signup_date DATE         NOT NULL
);

CREATE TABLE products (
    product_id   INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category     VARCHAR(60)  NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id        INT AUTO_INCREMENT PRIMARY KEY,
    customer_id     INT NOT NULL,
    order_date      DATE NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'Pending',
    discount_amount DECIMAL(10,2) NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT
);

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT
);

CREATE TABLE payments (
    payment_id   INT AUTO_INCREMENT PRIMARY KEY,
    order_id     INT NOT NULL UNIQUE,
    payment_date DATE NOT NULL,
    amount_paid  DECIMAL(10,2) NOT NULL,
    method       VARCHAR(30) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

INSERT INTO customers (full_name, city, signup_date) VALUES
('Arjun Rao',    'Chennai',   '2026-01-10'),
('Priya Sharma', 'Bengaluru', '2026-02-15'),
('Vikram Menon', 'Chennai',   '2026-03-20'),
('Divya Iyer',   'Mumbai',    '2026-04-05'),
('Karthik Nair', 'Hyderabad', '2026-05-12');

INSERT INTO products (product_name, category, unit_price) VALUES
('Laptop Pro',          'Electronics', 60000.00),
('Wireless Mouse',      'Electronics',  1000.00),
('Office Chair',        'Furniture',    8000.00),
('Standing Desk',       'Furniture',   15000.00),
('Coffee Maker',        'Appliances',   4000.00),
('Mechanical Keyboard', 'Electronics',  3000.00);

INSERT INTO orders (customer_id, order_date, status, discount_amount) VALUES
(1, '2026-10-05', 'Completed', NULL),
(1, '2026-10-18', 'Completed',  500.00),
(1, '2026-11-02', 'Completed', NULL),
(1, '2026-12-01', 'Pending',    200.00),
(2, '2026-10-18', 'Completed', 1000.00),
(2, '2026-11-15', 'Completed', NULL),
(3, '2026-12-05', 'Pending',   NULL);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 60000.00),
(1, 2, 2,  1000.00),
(2, 3, 1,  8000.00),
(2, 6, 1,  3000.00),
(3, 5, 2,  4000.00),
(4, 2, 3,  1000.00),
(5, 1, 1, 60000.00),
(5, 4, 1, 15000.00),
(6, 3, 2,  8000.00),
(7, 6, 2,  3000.00),
(7, 5, 1,  4000.00);

INSERT INTO payments (order_id, payment_date, amount_paid, method) VALUES
(1, '2026-10-05', 62000.00, 'Card'),
(2, '2026-10-18', 10500.00, 'UPI'),
(3, '2026-11-02',  8000.00, 'Card'),
(5, '2026-10-18', 74000.00, 'NetBanking'),
(6, '2026-11-15', 16000.00, 'UPI');