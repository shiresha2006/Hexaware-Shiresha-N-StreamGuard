DROP DATABASE IF EXISTS BankTransferDB;
CREATE DATABASE BankTransferDB;
USE BankTransferDB;

CREATE TABLE accounts (
    account_id   INT PRIMARY KEY,
    holder_name  VARCHAR(80) NOT NULL,
    balance      DECIMAL(12,2) NOT NULL CHECK (balance >= 0),
    status       VARCHAR(20) NOT NULL DEFAULT 'Active'
);

CREATE TABLE transactions (
    txn_id        INT AUTO_INCREMENT PRIMARY KEY,
    account_id    INT NOT NULL,
    txn_date      DATETIME NOT NULL,
    txn_type      VARCHAR(20) NOT NULL, -- 'Credit', 'Debit', 'Fee'
    amount        DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    balance_after DECIMAL(12,2) NOT NULL,
    description   VARCHAR(100),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE RESTRICT
);

INSERT INTO accounts (account_id, holder_name, balance, status) VALUES
(101, 'Arjun Rao',    50000.00, 'Active'),
(102, 'Priya Sharma', 20000.00, 'Active'),
(103, 'Vikram Menon',  3000.00, 'Frozen');

INSERT INTO transactions (account_id, txn_date, txn_type, amount, balance_after, description) VALUES
(101, '2026-12-01 10:00:00', 'Credit', 50000.00, 50000.00, 'Opening Balance'),
(101, '2026-12-05 14:30:00', 'Debit',   5000.00, 45000.00, 'Utility Payment'),
(101, '2026-12-10 09:15:00', 'Credit', 10000.00, 55000.00, 'Salary Bonus'),
(101, '2026-12-15 16:45:00', 'Debit',   5000.00, 50000.00, 'Rent Transfer'),
(102, '2026-12-01 10:00:00', 'Credit', 20000.00, 20000.00, 'Opening Balance');