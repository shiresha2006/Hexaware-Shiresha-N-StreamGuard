CREATE DATABASE RetailPriceAuditDB;
GO
USE RetailPriceAuditDB;
GO

CREATE TABLE product_price (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL,
    SellingPrice DECIMAL(10,2) NOT NULL,
    LastUpdated DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE price_audit (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    OldPrice DECIMAL(10,2) NOT NULL,
    NewPrice DECIMAL(10,2) NOT NULL,
    ChangedBy VARCHAR(128) NOT NULL,
    ChangedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE rejected_price_attempts (
    AttemptID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    AttemptedPrice DECIMAL(10,2) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL,
    AttemptedBy VARCHAR(128) NOT NULL,
    AttemptedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Reason VARCHAR(255) NOT NULL
);

INSERT INTO product_price (ProductName, CostPrice, SellingPrice) VALUES
('Wireless Mouse', 350.00, 799.00),
('Mechanical Keyboard', 1800.00, 3499.00),
('USB-C Hub', 600.00, 1299.00);
GO