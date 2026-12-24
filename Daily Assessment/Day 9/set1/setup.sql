CREATE DATABASE RetailFulfilmentDB;
GO
USE RetailFulfilmentDB;
GO

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(120) UNIQUE NOT NULL
);

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL,      -- Sensitive (to hide)
    SupplierName VARCHAR(100) NOT NULL,   -- Sensitive (to hide)
    UnitPrice DECIMAL(10,2) NOT NULL,
    StockQty INT NOT NULL CHECK (StockQty >= 0),
    ReorderLevel INT NOT NULL DEFAULT 10
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    OrderNumber VARCHAR(30) UNIQUE NOT NULL,
    CustomerID INT NOT NULL REFERENCES Customers(CustomerID),
    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Status VARCHAR(20) NOT NULL CHECK (Status IN ('Pending','Shipped','Delivered','Cancelled')),
    TotalAmount DECIMAL(12,2) NOT NULL DEFAULT 0
);

CREATE TABLE OrderLines (
    OrderLineID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL REFERENCES Orders(OrderID),
    ProductID INT NOT NULL REFERENCES Products(ProductID),
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL
);

CREATE TABLE OrderFollowUps (
    FollowUpID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL REFERENCES Orders(OrderID),
    Note VARCHAR(255) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

-- Seed data
INSERT INTO Customers (FullName, Email) VALUES
('Asha Nair', 'asha@example.com'),
('Rohan Mehta', 'rohan@example.com');

INSERT INTO Products (ProductName, CostPrice, SupplierName, UnitPrice, StockQty, ReorderLevel) VALUES
('Wireless Mouse', 350.00, 'TechSource Ltd', 799.00, 25, 10),
('Mechanical Keyboard', 1800.00, 'KeyCraft Pvt', 3499.00, 5, 10),
('USB-C Hub', 600.00, 'PortLink Corp', 1299.00, 8, 15);

INSERT INTO Orders (OrderNumber, CustomerID, OrderDate, Status, TotalAmount) VALUES
('ORD-1001', 1, DATEADD(DAY, -5, SYSDATETIME()), 'Pending', 799.00),
('ORD-1002', 2, DATEADD(DAY, -4, SYSDATETIME()), 'Pending', 3499.00),
('ORD-1003', 1, DATEADD(DAY, -1, SYSDATETIME()), 'Shipped', 1299.00);

INSERT INTO OrderLines (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1, 1, 799.00),
(2, 2, 1, 3499.00),
(3, 3, 1, 1299.00);
GO