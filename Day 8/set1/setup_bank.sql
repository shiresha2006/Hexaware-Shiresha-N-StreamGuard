-- ============================================================
-- STEP 1: Drop & Recreate Database, Tables, and Seed Data
-- ============================================================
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
    txn_type      VARCHAR(20) NOT NULL,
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

-- ============================================================
-- STEP 2: Create Stored Procedure (sp_transfer_funds)
-- ============================================================
DROP PROCEDURE IF EXISTS sp_transfer_funds;

DELIMITER //
CREATE PROCEDURE sp_transfer_funds(
    IN p_from_acc   INT,
    IN p_to_acc     INT,
    IN p_amount     DECIMAL(12,2),
    IN p_force_fail BOOLEAN
)
BEGIN
    DECLARE v_from_bal    DECIMAL(12,2);
    DECLARE v_to_bal      DECIMAL(12,2);
    DECLARE v_from_status VARCHAR(20);
    DECLARE v_to_status   VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Lock both rows to prevent race conditions
    SELECT balance, status INTO v_from_bal, v_from_status
    FROM accounts WHERE account_id = p_from_acc FOR UPDATE;

    SELECT balance, status INTO v_to_bal, v_to_status
    FROM accounts WHERE account_id = p_to_acc FOR UPDATE;

    -- Validate account statuses and balance
    IF v_from_status <> 'Active' OR v_to_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer failed: Account is not Active.';
    END IF;

    IF v_from_bal < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer failed: Insufficient balance.';
    END IF;

    -- Debit sender
    UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_from_acc;

    -- Simulated failure after debit (for rollback proof)
    IF p_force_fail THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Simulated system crash after debit — rolling back!';
    END IF;

    -- Credit receiver
    UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_to_acc;

    -- Record both transactions
    INSERT INTO transactions (account_id, txn_date, txn_type, amount, balance_after, description)
    VALUES
        (p_from_acc, NOW(), 'Debit',  p_amount, v_from_bal - p_amount, CONCAT('Transfer to ', p_to_acc)),
        (p_to_acc,   NOW(), 'Credit', p_amount, v_to_bal   + p_amount, CONCAT('Transfer from ', p_from_acc));

    COMMIT;
END //
DELIMITER ;