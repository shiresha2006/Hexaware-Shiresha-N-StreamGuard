USE RetailFulfilmentDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrder
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT,
    @OrderNumber VARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @UnitPrice DECIMAL(10,2);
    DECLARE @StockQty INT;
    DECLARE @OrderID INT;
    DECLARE @Total DECIMAL(12,2);

    IF @Quantity <= 0
    BEGIN
        THROW 50001, 'Quantity must be greater than zero.', 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Lock row for update to prevent race conditions
        SELECT @UnitPrice = UnitPrice, @StockQty = StockQty
        FROM Products WITH (UPDLOCK, ROWLOCK)
        WHERE ProductID = @ProductID;

        IF @UnitPrice IS NULL
            THROW 50002, 'Product does not exist.', 1;

        IF @StockQty < @Quantity
            THROW 50003, 'Insufficient stock available.', 1;

        SET @OrderNumber = 'ORD-' + CONVERT(VARCHAR(20), NEXT VALUE FOR dbo.SeqOrderNo);
        SET @Total = @UnitPrice * @Quantity;

        INSERT INTO Orders (OrderNumber, CustomerID, Status, TotalAmount)
        VALUES (@OrderNumber, @CustomerID, 'Pending', @Total);

        SET @OrderID = SCOPE_IDENTITY();

        INSERT INTO OrderLines (OrderID, ProductID, Quantity, UnitPrice)
        VALUES (@OrderID, @ProductID, @Quantity, @UnitPrice);

        UPDATE Products
        SET StockQty = StockQty - @Quantity
        WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Sequence for unique order numbers
IF OBJECT_ID('dbo.SeqOrderNo', 'SO') IS NULL
    CREATE SEQUENCE dbo.SeqOrderNo AS INT START WITH 2001 INCREMENT BY 1;
GO

-- Test execution
DECLARE @OutOrderNo VARCHAR(30);
EXEC dbo.usp_PlaceOrder
    @CustomerID = 1,
    @ProductID = 1,
    @Quantity = 2,
    @OrderNumber = @OutOrderNo OUTPUT;

SELECT @OutOrderNo AS CreatedOrderNumber;
GO



-- Scalar function: order total including tax rate (e.g. 0.18 for 18%)
CREATE OR ALTER FUNCTION dbo.fn_OrderTotalWithTax (
    @OrderID INT,
    @TaxRate DECIMAL(5,4)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Subtotal DECIMAL(12,2);

    SELECT @Subtotal = ISNULL(SUM(Quantity * UnitPrice), 0)
    FROM OrderLines
    WHERE OrderID = @OrderID;

    RETURN ROUND(@Subtotal * (1 + @TaxRate), 2);
END;
GO

-- Inline Table-Valued Function (iTVF): customer's orders
CREATE OR ALTER FUNCTION dbo.fn_GetCustomerOrders (
    @CustomerID INT
)
RETURNS TABLE
AS
RETURN (
    SELECT OrderID, OrderNumber, OrderDate, Status, TotalAmount
    FROM Orders
    WHERE CustomerID = @CustomerID
);
GO

-- Test both functions
SELECT OrderID, OrderNumber, dbo.fn_OrderTotalWithTax(OrderID, 0.18) AS TotalWithGST
FROM Orders;

SELECT * FROM dbo.fn_GetCustomerOrders(1);
GO