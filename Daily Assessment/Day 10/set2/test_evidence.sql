USE BankGuardDB;
GO

-- 1. Test audit trigger on account_transaction
INSERT INTO dbo.account_transaction (AccountID, TxnType, Amount) VALUES (1, 'Deposit', 500.00);
UPDATE dbo.account_transaction SET Amount = 600.00 WHERE TxnID = 1;
DELETE FROM dbo.account_transaction WHERE TxnID = 1;
SELECT * FROM dbo.transaction_audit;

-- 2. Batch update of 5 accounts where SAV-1004 violates the rule (-200.00)
BEGIN TRY
    UPDATE dbo.vw_accounts
    SET Balance = Balance - 1000.00
    WHERE AccountNumber IN ('SAV-1001', 'SAV-1002', 'SAV-1003', 'SAV-1004', 'CHK-2001');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;

-- Confirm none of the 5 rows changed (atomic failure)
SELECT * FROM dbo.accounts;
GO