USE RetailPriceAuditDB;
GO

-- 1. Single-row valid update
UPDATE dbo.product_price
SET SellingPrice = 849.00
WHERE ProductID = 1;

-- 2. Single-row invalid update (below cost of 1800.00)
UPDATE dbo.product_price
SET SellingPrice = 1500.00
WHERE ProductID = 2;

-- 3. Multi-row update: one valid (ProductID = 1), one invalid (ProductID = 3, cost 600.00)
UPDATE dbo.product_price
SET SellingPrice = CASE ProductID
    WHEN 1 THEN 899.00
    WHEN 3 THEN 500.00
END
WHERE ProductID IN (1, 3);

-- Verify evidence
SELECT * FROM dbo.product_price;
SELECT * FROM dbo.price_audit;
SELECT * FROM dbo.rejected_price_attempts;
GO