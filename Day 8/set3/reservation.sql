USE RetailInventoryDB;

-- [Screenshot 1: BEFORE reservation -> 4K Monitor (product_id = 4) has stock_qty = 6]
SELECT product_id, product_name, stock_qty FROM products WHERE product_id = 4;

-- Valid reservation: Arjun Rao orders 2 x 4K Monitor
CALL sp_reserve_inventory('Arjun Rao', 4, 2);

-- [Screenshot 2: AFTER valid reservation -> stock_qty = 4, 1 order & 1 order line inserted]
SELECT product_id, product_name, stock_qty FROM products WHERE product_id = 4;
SELECT * FROM orders;
SELECT * FROM order_lines;

-- Deliberate rollback: Priya Sharma tries to order 10 x 4K Monitor (only 4 left)
CALL sp_reserve_inventory('Priya Sharma', 4, 10);

-- [Screenshot 3: Verify rollback -> stock_qty is STILL 4, no new order inserted]
SELECT product_id, product_name, stock_qty FROM products WHERE product_id = 4;
SELECT * FROM orders;
SELECT * FROM order_lines;