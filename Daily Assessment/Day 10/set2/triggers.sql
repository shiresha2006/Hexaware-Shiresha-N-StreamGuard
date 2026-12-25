USE BankGuardDB;
GO

-- Task 1: AFTER INSERT, UPDATE, DELETE trigger on account_transaction
CREATE OR ALTER TRIGGER dbo.trg_account_transaction_audit
ON dbo.account_transaction
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERTs
    INSERT INTO dbo.transaction_audit (TxnID, AccountID, Operation, OldAmount, NewAmount, ChangedBy)
    SELECT i.TxnID, i.AccountID, 'INSERT', NULL, i.Amount, SUSER_SNAME()
    FROM inserted i
    LEFT JOIN deleted d ON i.TxnID = d.TxnID
    WHERE d.TxnID IS NULL;

    -- UPDATEs
    INSERT INTO dbo.transaction_audit (TxnID, AccountID, Operation, OldAmount, NewAmount, ChangedBy)
    SELECT i.TxnID, i.AccountID, 'UPDATE', d.Amount, i.Amount, SUSER_SNAME()
    FROM inserted i
    INNER JOIN deleted d ON i.TxnID = d.TxnID;

    -- DELETEs
    INSERT INTO dbo.transaction_audit (TxnID, AccountID, Operation, OldAmount, NewAmount, ChangedBy)
    SELECT d.TxnID, d.AccountID, 'DELETE', d.Amount, NULL, SUSER_SNAME()
    FROM deleted d
    LEFT JOIN inserted i ON d.TxnID = i.TxnID
    WHERE i.TxnID IS NULL;
END;
GO

-- Task 2: INSTEAD OF UPDATE trigger on vw_accounts blocking negative Savings balance
CREATE OR ALTER TRIGGER dbo.trg_vw_accounts_block_negative
ON dbo.vw_accounts
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        WHERE i.AccountType = 'Savings'
          AND i.Balance < 0
    )
    BEGIN
        THROW 52001, 'Update blocked: Savings account balance cannot be negative.', 1;
    END;

    UPDATE a
    SET a.Balance = i.Balance
    FROM dbo.accounts a
    INNER JOIN inserted i ON a.AccountID = i.AccountID;
END;
GO