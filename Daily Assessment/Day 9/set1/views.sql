USE RetailFulfilmentDB;
GO

-- 1a. Order summary hiding CostPrice and SupplierName
CREATE OR ALTER VIEW dbo.vw_order_summary AS
SELECT
    o.OrderID,
    o.OrderNumber,
    c.FullName AS CustomerName,
    o.OrderDate,
    o.Status,
    p.ProductName,
    ol.Quantity,
    ol.UnitPrice,
    (ol.Quantity * ol.UnitPrice) AS LineTotal
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
INNER JOIN OrderLines ol ON o.OrderID = ol.OrderID
INNER JOIN Products p ON ol.ProductID = p.ProductID;
GO

-- 1b. Low stock products view (hiding CostPrice and SupplierName)
CREATE OR ALTER VIEW dbo.vw_low_stock AS
SELECT
    ProductID,
    ProductName,
    UnitPrice,
    StockQty,
    ReorderLevel
FROM Products
WHERE StockQty <= ReorderLevel;
GO

-- 1c. Updatable view with WITH CHECK OPTION
CREATE OR ALTER VIEW dbo.vw_pending_orders AS
SELECT OrderID, OrderNumber, CustomerID, OrderDate, Status, TotalAmount
FROM Orders
WHERE Status = 'Pending'
WITH CHECK OPTION;
GO

-- Test views
SELECT * FROM dbo.vw_order_summary;
SELECT * FROM dbo.vw_low_stock;

-- Valid update through view (remains 'Pending')
UPDATE dbo.vw_pending_orders SET TotalAmount = 850.00 WHERE OrderID = 1;

-- Invalid update (violates WITH CHECK OPTION because Status would leave 'Pending')
--UPDATE dbo.vw_pending_orders SET Status = 'Shipped' WHERE OrderID = 1;
GO