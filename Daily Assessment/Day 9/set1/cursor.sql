USE RetailFulfilmentDB;
GO

-- Cursor-based procedure
CREATE OR ALTER PROCEDURE dbo.usp_CreatePendingFollowUps_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @OrderID INT;
    DECLARE @OrderNumber VARCHAR(30);

    DECLARE pending_cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT OrderID, OrderNumber
        FROM Orders
        WHERE Status = 'Pending'
          AND OrderDate < DATEADD(DAY, -3, SYSDATETIME());

    OPEN pending_cur;
    FETCH NEXT FROM pending_cur INTO @OrderID, @OrderNumber;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO OrderFollowUps (OrderID, Note)
        VALUES (@OrderID, CONCAT('Follow-up required for delayed order ', @OrderNumber));

        FETCH NEXT FROM pending_cur INTO @OrderID, @OrderNumber;
    END;

    CLOSE pending_cur;
    DEALLOCATE pending_cur;
END;
GO

-- Execute cursor version
EXEC dbo.usp_CreatePendingFollowUps_Cursor;

-- Set-based rewrite (preferred)
INSERT INTO OrderFollowUps (OrderID, Note)
SELECT OrderID, CONCAT('Follow-up required for delayed order ', OrderNumber)
FROM Orders
WHERE Status = 'Pending'
  AND OrderDate < DATEADD(DAY, -3, SYSDATETIME());

SELECT * FROM OrderFollowUps;
GO