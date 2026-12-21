CREATE DATABASE IF NOT EXISTS RetailInventoryDB;
USE RetailInventoryDB;

CREATE TABLE Categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE Suppliers (
    supplier_id    INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name  VARCHAR(100) NOT NULL,
    supplier_phone VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE Warehouses (
    warehouse_id   INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name VARCHAR(60) NOT NULL UNIQUE,
    location       VARCHAR(100) NOT NULL
);

CREATE TABLE Products (
    sku             VARCHAR(20) PRIMARY KEY,
    product_name    VARCHAR(120) NOT NULL,
    category_id     INT NOT NULL,
    supplier_id     INT NOT NULL,
    is_discontinued TINYINT(1) NOT NULL DEFAULT 0,
    CONSTRAINT FK_Products_Categories FOREIGN KEY (category_id)
        REFERENCES Categories(category_id) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Products_Suppliers FOREIGN KEY (supplier_id)
        REFERENCES Suppliers(supplier_id) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE Stock (
    stock_id      INT AUTO_INCREMENT PRIMARY KEY,
    sku           VARCHAR(20) NOT NULL,
    warehouse_id  INT NOT NULL,
    quantity      INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 10,
    CONSTRAINT UQ_Stock_Sku_Wh UNIQUE (sku, warehouse_id),
    CONSTRAINT CHK_Stock_Qty CHECK (quantity >= 0),
    CONSTRAINT CHK_Stock_Reorder CHECK (reorder_level >= 0),
    CONSTRAINT FK_Stock_Products FOREIGN KEY (sku)
        REFERENCES Products(sku) ON DELETE CASCADE,
    CONSTRAINT FK_Stock_Warehouses FOREIGN KEY (warehouse_id)
        REFERENCES Warehouses(warehouse_id) ON DELETE NO ACTION
);