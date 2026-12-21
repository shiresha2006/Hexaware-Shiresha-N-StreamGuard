USE RetailInventoryDB;

INSERT INTO Categories (category_name) VALUES
('Electronics'), ('Apparel'), ('Home'), ('Books'), ('Beauty'),
('Sports'), ('Toys'), ('Grocery'), ('Furniture'), ('Office');

INSERT INTO Suppliers (supplier_name, supplier_phone) VALUES
('TechSource', '9800000001'), ('StyleHub', '9800000002'), ('HomeCraft', '9800000003'),
('ReadMore', '9800000004'), ('GlowCare', '9800000005'), ('FitGear', '9800000006'),
('PlayTime', '9800000007'), ('FreshMart', '9800000008'), ('OakLine', '9800000009'),
('DeskPro', '9800000010');

INSERT INTO Warehouses (warehouse_name, location) VALUES
('WH-North', 'Delhi'), ('WH-South', 'Chennai'), ('WH-West', 'Mumbai'),
('WH-East', 'Kolkata'), ('WH-Central', 'Hyderabad'), ('WH-BLR', 'Bengaluru'),
('WH-PNQ', 'Pune'), ('WH-AMD', 'Ahmedabad'), ('WH-JAI', 'Jaipur'), ('WH-LKO', 'Lucknow');

INSERT INTO Products (sku, product_name, category_id, supplier_id, is_discontinued) VALUES
('SKU001', 'Wireless Mouse', 1, 1, 0), ('SKU002', 'Cotton T-Shirt', 2, 2, 0),
('SKU003', 'Table Lamp', 3, 3, 0), ('SKU004', 'SQL Handbook', 4, 4, 0),
('SKU005', 'Face Serum', 5, 5, 0), ('SKU006', 'Yoga Mat', 6, 6, 0),
('SKU007', 'Building Blocks', 7, 7, 0), ('SKU008', 'Green Tea Pack', 8, 8, 0),
('SKU009', 'Old Wooden Stool', 9, 9, 1), ('SKU010', 'Classic Stapler', 10, 10, 1);

INSERT INTO Stock (sku, warehouse_id, quantity, reorder_level) VALUES
('SKU001', 1, 50, 10), ('SKU002', 2, 120, 20), ('SKU003', 3, 35, 10),
('SKU004', 4, 80, 15), ('SKU005', 5, 60, 15), ('SKU006', 6, 40, 10),
('SKU007', 7, 90, 20), ('SKU008', 8, 150, 30), ('SKU009', 9, 5, 5),
('SKU010', 10, 0, 5);

-- === Four deliberately failing inserts (run ONE at a time) ===
-- 1) Duplicate Primary Key (Error 1062)
INSERT INTO Products (sku, product_name, category_id, supplier_id)
VALUES ('SKU001', 'Duplicate Mouse', 1, 1);

-- 2) Missing Parent / Foreign Key violation (Error 1452)
INSERT INTO Products (sku, product_name, category_id, supplier_id)
VALUES ('SKU999', 'Ghost Item', 999, 1);

-- 3) Negative Quantity / CHECK violation (Error 3819)
INSERT INTO Stock (sku, warehouse_id, quantity, reorder_level)
VALUES ('SKU001', 2, -5, 10);

-- 4) NULL in mandatory column (Error 1048)
INSERT INTO Products (sku, product_name, category_id, supplier_id)
VALUES ('SKU011', NULL, 1, 1);

-- === UPDATE & DELETE with SELECT before and after ===
SELECT * FROM Suppliers WHERE supplier_id = 1;
UPDATE Suppliers SET supplier_phone = '9811111111' WHERE supplier_id = 1;
SELECT * FROM Suppliers WHERE supplier_id = 1;

SELECT * FROM Products WHERE is_discontinued = 1;
DELETE FROM Products WHERE is_discontinued = 1;
SELECT * FROM Products;