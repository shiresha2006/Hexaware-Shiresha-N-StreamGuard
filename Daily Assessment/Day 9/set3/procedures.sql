USE TelecomDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Recharge
    @SubscriberID INT,
    @PlanID INT,
    @Amount DECIMAL(10,2),
    @NewBalance DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @PlanAmount DECIMAL(10,2);
    DECLARE @ValidityDays INT;
    DECLARE @AccountType VARCHAR(15);

    IF @Amount <= 0
        THROW 52001, 'Recharge amount must be greater than zero.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @AccountType = AccountType
        FROM Subscribers WITH (UPDLOCK, ROWLOCK)
        WHERE SubscriberID = @SubscriberID;

        IF @AccountType IS NULL
            THROW 52002, 'Subscriber not found.', 1;

        IF @AccountType <> 'Prepaid'
            THROW 52003, 'Recharges apply only to prepaid subscribers.', 1;

        SELECT @PlanAmount = PlanAmount, @ValidityDays = ValidityDays
        FROM Plans
        WHERE PlanID = @PlanID;

        IF @PlanAmount IS NULL
            THROW 52004, 'Invalid plan selected.', 1;

        IF @Amount < @PlanAmount
            THROW 52005, 'Amount is less than the selected plan cost.', 1;

        UPDATE Subscribers
        SET Balance = Balance + @Amount,
            ValidityEndDate = DATEADD(DAY, @ValidityDays,
                CASE WHEN ValidityEndDate IS NULL OR ValidityEndDate < CAST(GETDATE() AS DATE)
                     THEN CAST(GETDATE() AS DATE)
                     ELSE ValidityEndDate
                END),
            @NewBalance = Balance + @Amount
        WHERE SubscriberID = @SubscriberID;

        INSERT INTO RechargeHistory (SubscriberID, PlanID, Amount)
        VALUES (@SubscriberID, @PlanID, @Amount);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Test procedure
DECLARE @Bal DECIMAL(10,2);
EXEC dbo.usp_Recharge @SubscriberID = 1, @PlanID = 1, @Amount = 199.00, @NewBalance = @Bal OUTPUT;
SELECT @Bal AS UpdatedBalance;
GO



CREATE OR ALTER FUNCTION dbo.fn_ValidityDaysLeft (
    @SubscriberID INT
)
RETURNS INT
AS
BEGIN
    DECLARE @EndDate DATE;
    SELECT @EndDate = ValidityEndDate FROM Subscribers WHERE SubscriberID = @SubscriberID;

    IF @EndDate IS NULL OR @EndDate < CAST(GETDATE() AS DATE)
        RETURN 0;

    RETURN DATEDIFF(DAY, CAST(GETDATE() AS DATE), @EndDate);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_GetLastFiveRecharges (
    @SubscriberID INT
)
RETURNS TABLE
AS
RETURN (
    SELECT TOP (5)
        r.RechargeID,
        p.PlanName,
        r.Amount,
        r.RechargeDate
    FROM RechargeHistory r
    INNER JOIN Plans p ON r.PlanID = p.PlanID
    WHERE r.SubscriberID = @SubscriberID
    ORDER BY r.RechargeDate DESC
);
GO

SELECT SubscriberID, PhoneNumber, dbo.fn_ValidityDaysLeft(SubscriberID) AS DaysLeft
FROM dbo.vw_prepaid_subscribers;

SELECT * FROM dbo.fn_GetLastFiveRecharges(1);
GO