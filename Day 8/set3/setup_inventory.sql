DROP DATABASE IF EXISTS RetailInventoryDB;
CREATE DATABASE RetailInventoryDB;
USE RetailInventoryDB;

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(80) NOT NULL UNIQUE,
    category     VARCHAR(40) NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    stock_qty    INT NOT NULL CHECK (stock_qty >= 0)
);

CREATE TABLE orders (
    order_id      INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL,
    order_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount  DECIMAL(12,2) NOT NULL CHECK (total_amount >= 0),
    status        VARCHAR(20) NOT NULL DEFAULT 'Reserved'
);

CREATE TABLE order_lines (
    line_id    INT AUTO_INCREMENT PRIMARY KEY,
    order_id   INT NOT NULL,
    product_id INT NOT NULL,
    qty        INT NOT NULL CHECK (qty > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id)     ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT
);

CREATE TABLE monthly_sales (
    sale_id      INT AUTO_INCREMENT PRIMARY KEY,
    product_id   INT NOT NULL,
    sale_month   DATE NOT NULL, -- First day of the month
    units_sold   INT NOT NULL CHECK (units_sold >= 0),
    sales_amount DECIMAL(12,2) NOT NULL CHECK (sales_amount >= 0),
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

INSERT INTO products (product_id, product_name, category, unit_price, stock_qty) VALUES
-- Electronics (avg stock = 24.00)
(1, 'Wireless Mouse',       'Electronics',  1200.00,  50),
(2, 'Mechanical Keyboard',  'Electronics',  3500.00,  12),
(3, 'USB-C Hub',            'Electronics',  2200.00,  28),
(4, '4K Monitor',           'Electronics', 22000.00,   6),
-- Apparel (avg stock = 42.00)
(5, 'Cotton T-Shirt',       'Apparel',       600.00, 100),
(6, 'Denim Jeans',          'Apparel',      1800.00,  40),
(7, 'Running Jacket',       'Apparel',      2800.00,  20),
(8, 'Wool Sweater',         'Apparel',      2400.00,   8);

INSERT INTO monthly_sales (product_id, sale_month, units_sold, sales_amount) VALUES
-- Electronics
(1, '2026-10-01', 40,  48000.00),
(1, '2026-11-01', 55,  66000.00),
(1, '2026-12-01', 70,  84000.00),
(2, '2026-10-01', 15,  52500.00),
(2, '2026-11-01', 20,  70000.00),
(2, '2026-12-01', 18,  63000.00),
(3, '2026-10-01', 12,  26400.00),
(3, '2026-11-01', 18,  39600.00),
(3, '2026-12-01', 25,  55000.00),
(4, '2026-10-01',  4,  88000.00),
(4, '2026-11-01',  5, 110000.00),
(4, '2026-12-01',  6, 132000.00),
-- Apparel
(5, '2026-10-01', 80,  48000.00),
(5, '2026-11-01', 90,  54000.00),
(5, '2026-12-01', 95,  57000.00),
(6, '2026-10-01', 35,  63000.00),
(6, '2026-11-01', 30,  54000.00),
(6, '2026-12-01', 45,  81000.00),
(7, '2026-10-01', 20,  56000.00),
(7, '2026-11-01', 25,  70000.00),
(7, '2026-12-01', 32,  89600.00),
(8, '2026-10-01', 10,  24000.00),
(8, '2026-11-01', 14,  33600.00),
(8, '2026-12-01', 12,  28800.00);

-- Stored procedure to reserve stock, create order, and insert order line atomically
DROP PROCEDURE IF EXISTS sp_reserve_inventory;

DELIMITER //
CREATE PROCEDURE sp_reserve_inventory(
    IN p_customer_name VARCHAR(80),
    IN p_product_id    INT,
    IN p_qty           INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_order_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Lock target product row
    SELECT stock_qty, unit_price
      INTO v_stock, v_price
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Reservation failed: Product does not exist.';
    END IF;

    IF v_stock < p_qty THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Reservation failed: Insufficient stock — rolling back!';
    END IF;

    -- 1. Decrement stock
    UPDATE products
    SET stock_qty = stock_qty - p_qty
    WHERE product_id = p_product_id;

    -- 2. Insert order header
    INSERT INTO orders (customer_name, total_amount, status)
    VALUES (p_customer_name, v_price * p_qty, 'Reserved');

    SET v_order_id = LAST_INSERT_ID();

    -- 3. Insert order line
    INSERT INTO order_lines (order_id, product_id, qty, unit_price)
    VALUES (v_order_id, p_product_id, p_qty, v_price);

    COMMIT;
END //
DELIMITER ;