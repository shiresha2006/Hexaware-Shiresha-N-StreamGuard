USE InsuranceDB;
GO

CREATE OR ALTER VIEW dbo.vw_policy_due AS
SELECT
    p.PolicyID,
    p.PolicyNumber,
    c.FullName AS CustomerName,
    c.Email AS CustomerEmail,
    p.BasePremium,
    p.NoClaimYears,
    p.Status,
    p.RenewalDueDate
FROM Policies p
INNER JOIN Customers c ON p.CustomerID = c.CustomerID
WHERE p.Status = 'Active'
  AND p.RenewalDueDate BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE));
GO

SELECT * FROM dbo.vw_policy_due;
GO