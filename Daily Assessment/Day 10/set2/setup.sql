CREATE DATABASE BankGuardDB;
GO
USE BankGuardDB;
GO

CREATE TABLE accounts (
    AccountID INT IDENTITY(1,1) PRIMARY KEY,
    AccountNumber VARCHAR(20) UNIQUE NOT NULL,
    AccountType VARCHAR(20) NOT NULL CHECK (AccountType IN ('Savings','Checking')),
    Balance DECIMAL(14,2) NOT NULL
);

CREATE TABLE account_transaction (
    TxnID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL REFERENCES accounts(AccountID),
    TxnType VARCHAR(15) NOT NULL CHECK (TxnType IN ('Deposit','Withdrawal')),
    Amount DECIMAL(14,2) NOT NULL CHECK (Amount > 0),
    TxnDate DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE transaction_audit (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    TxnID INT NULL,
    AccountID INT NULL,
    Operation VARCHAR(10) NOT NULL,
    OldAmount DECIMAL(14,2) NULL,
    NewAmount DECIMAL(14,2) NULL,
    ChangedBy VARCHAR(128) NOT NULL,
    ChangedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

INSERT INTO accounts (AccountNumber, AccountType, Balance) VALUES
('SAV-1001', 'Savings', 5000.00),
('SAV-1002', 'Savings', 1200.00),
('SAV-1003', 'Savings', 3000.00),
('SAV-1004', 'Savings', 800.00),
('CHK-2001', 'Checking', 500.00);
GO

CREATE OR ALTER VIEW dbo.vw_accounts AS
SELECT AccountID, AccountNumber, AccountType, Balance
FROM dbo.accounts;
GO