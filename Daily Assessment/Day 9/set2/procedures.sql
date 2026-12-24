USE InsuranceDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RenewPolicy
    @PolicyID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Status VARCHAR(20);
    DECLARE @BasePremium DECIMAL(12,2);
    DECLARE @NoClaimYears INT;
    DECLARE @NewPremium DECIMAL(12,2);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @Status = Status,
            @BasePremium = BasePremium,
            @NoClaimYears = NoClaimYears
        FROM Policies WITH (UPDLOCK, ROWLOCK)
        WHERE PolicyID = @PolicyID;

        IF @Status IS NULL
            THROW 51001, 'Policy not found.', 1;

        IF @Status <> 'Active'
            THROW 51002, 'Only active policies can be renewed.', 1;

        IF EXISTS (SELECT 1 FROM Claims WHERE PolicyID = @PolicyID AND ClaimStatus = 'Pending')
            THROW 51003, 'Policy cannot be renewed while a claim is pending.', 1;

        -- Apply 5% discount per claim-free year (capped at 25%)
        SET @NewPremium = dbo.fn_PremiumWithNoClaimDiscount(@BasePremium, @NoClaimYears);

        UPDATE Policies
        SET BasePremium = @NewPremium,
            RenewalDueDate = DATEADD(YEAR, 1, RenewalDueDate)
        WHERE PolicyID = @PolicyID;

        INSERT INTO PolicyAuditLog (PolicyID, Action, Details)
        VALUES (@PolicyID, 'RENEWAL', CONCAT('Renewed with new premium: ', @NewPremium));

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO



-- Scalar function: 5% discount per no-claim year, capped at 25%
CREATE OR ALTER FUNCTION dbo.fn_PremiumWithNoClaimDiscount (
    @BasePremium DECIMAL(12,2),
    @NoClaimYears INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @DiscountRate DECIMAL(5,2);
    SET @DiscountRate = CASE
        WHEN @NoClaimYears <= 0 THEN 0.00
        WHEN @NoClaimYears * 0.05 > 0.25 THEN 0.25
        ELSE @NoClaimYears * 0.05
    END;

    RETURN ROUND(@BasePremium * (1 - @DiscountRate), 2);
END;
GO

-- Inline TVF: renewal quotes for a given agent
CREATE OR ALTER FUNCTION dbo.fn_GetAgentRenewalQuotes (
    @AgentID INT
)
RETURNS TABLE
AS
RETURN (
    SELECT
        p.PolicyID,
        p.PolicyNumber,
        c.FullName AS CustomerName,
        p.BasePremium,
        p.NoClaimYears,
        dbo.fn_PremiumWithNoClaimDiscount(p.BasePremium, p.NoClaimYears) AS RenewalQuote,
        p.RenewalDueDate
    FROM Policies p
    INNER JOIN Customers c ON p.CustomerID = c.CustomerID
    WHERE p.AgentID = @AgentID
      AND p.Status = 'Active'
);
GO

-- Test functions and procedure
SELECT * FROM dbo.fn_GetAgentRenewalQuotes(1);
EXEC dbo.usp_RenewPolicy @PolicyID = 1;
SELECT * FROM PolicyAuditLog;
GO