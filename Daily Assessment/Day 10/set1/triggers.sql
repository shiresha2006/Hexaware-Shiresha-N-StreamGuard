USE RetailPriceAuditDB;
GO

-- Task 1: AFTER UPDATE trigger (set-based, multi-row safe)
CREATE OR ALTER TRIGGER dbo.trg_product_price_audit
ON dbo.product_price
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(SellingPrice)
        RETURN;

    INSERT INTO dbo.price_audit (ProductID, OldPrice, NewPrice, ChangedBy, ChangedAt)
    SELECT
        i.ProductID,
        d.SellingPrice AS OldPrice,
        i.SellingPrice AS NewPrice,
        SUSER_SNAME() AS ChangedBy,
        SYSDATETIME() AS ChangedAt
    FROM inserted i
    INNER JOIN deleted d ON i.ProductID = d.ProductID
    WHERE i.SellingPrice <> d.SellingPrice;
END;
GO

-- Task 2: INSTEAD OF UPDATE trigger that blocks prices below cost and logs rejected attempts
-- Note: An INSTEAD OF trigger replaces the UPDATE statement, so it handles both logging
-- invalid attempts and applying valid updates.
CREATE OR ALTER TRIGGER dbo.trg_product_price_block_below_cost
ON dbo.product_price
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Log every rejected attempt (where new SellingPrice < new CostPrice)
    INSERT INTO dbo.rejected_price_attempts (ProductID, AttemptedPrice, CostPrice, AttemptedBy, Reason)
    SELECT
        i.ProductID,
        i.SellingPrice,
        i.CostPrice,
        SUSER_SNAME(),
        'Rejected: SellingPrice cannot be lower than CostPrice.'
    FROM inserted i
    WHERE i.SellingPrice < i.CostPrice;

    -- Apply only the valid rows (SellingPrice >= CostPrice)
    UPDATE p
    SET
        p.ProductName = i.ProductName,
        p.CostPrice = i.CostPrice,
        p.SellingPrice = i.SellingPrice,
        p.LastUpdated = SYSDATETIME()
    FROM dbo.product_price p
    INNER JOIN inserted i ON p.ProductID = i.ProductID
    WHERE i.SellingPrice >= i.CostPrice;
END;
GO