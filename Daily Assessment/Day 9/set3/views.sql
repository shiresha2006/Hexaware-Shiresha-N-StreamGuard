USE TelecomDB;
GO

-- Row-level hiding of Postpaid users
CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers AS
SELECT
    SubscriberID,
    PhoneNumber,
    FullName,
    Balance,
    ValidityEndDate
FROM Subscribers
WHERE AccountType = 'Prepaid';
GO

-- Recharge summary view (prepaid only)
CREATE OR ALTER VIEW dbo.vw_recharge_summary AS
SELECT
    s.SubscriberID,
    s.PhoneNumber,
    COUNT(r.RechargeID) AS TotalRecharges,
    ISNULL(SUM(r.Amount), 0) AS TotalAmountRecharged,
    MAX(r.RechargeDate) AS LastRechargeDate
FROM dbo.vw_prepaid_subscribers s
LEFT JOIN RechargeHistory r ON s.SubscriberID = r.SubscriberID
GROUP BY s.SubscriberID, s.PhoneNumber;
GO

SELECT * FROM dbo.vw_prepaid_subscribers;
SELECT * FROM dbo.vw_recharge_summary;
GO