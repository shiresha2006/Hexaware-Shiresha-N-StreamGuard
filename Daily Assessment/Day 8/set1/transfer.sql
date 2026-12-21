USE BankTransferDB;

-- ============================================================
-- TASK 1: Funds Transfer with Validation, Error Handling & COMMIT/ROLLBACK
-- ============================================================
DELIMITER //
CREATE PROCEDURE sp_transfer_funds(
    IN p_from_acc INT,
    IN p_to_acc   INT,
    IN p_amount   DECIMAL(12,2),
    IN p_force_fail BOOLEAN
)
BEGIN
    DECLARE v_bal DECIMAL(12,2);
    DECLARE v_from_status VARCHAR(20);
    DECLARE v_to_status   VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Lock rows to prevent race conditions
    SELECT balance, status INTO v_bal, v_from_status
    FROM accounts WHERE account_id = p_from_acc FOR UPDATE;

    SELECT status INTO v_to_status
    FROM accounts WHERE account_id = p_to_acc FOR UPDATE;

    -- Validate account statuses and balance
    IF v_from_status <> 'Active' OR v_to_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer failed: Account is not Active.';
    END IF;

    IF v_bal < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer failed: Insufficient balance.';
    END IF;

    -- Debit sender
    UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_from_acc;

    -- TASK 2: Deliberate failure after debit to prove rollback
    IF p_force_fail THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Simulated system crash after debit — rolling back!';
    END IF;

    -- Credit receiver
    UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_to_acc;

    INSERT INTO transactions (account_id, txn_date, txn_type, amount, balance_after, description)
    VALUES
        (p_from_acc, NOW(), 'Debit',  p_amount, v_bal - p_amount, CONCAT('Transfer to ', p_to_acc)),
        (p_to_acc,   NOW(), 'Credit', p_amount, (SELECT balance FROM accounts WHERE account_id = p_to_acc), CONCAT('Transfer from ', p_from_acc));

    COMMIT;
END //
DELIMITER ;

-- [Screenshot 1: BEFORE valid transfer]
SELECT * FROM accounts WHERE account_id IN (101, 102);

-- Run valid transfer (101 -> 102, 5000.00)
CALL sp_transfer_funds(101, 102, 5000.00, FALSE);

-- [Screenshot 2: AFTER valid transfer -> 101 = 45000.00, 102 = 25000.00]
SELECT * FROM accounts WHERE account_id IN (101, 102);

-- ============================================================
-- TASK 2: Deliberate Failure After Debit (Rollback Proof)
-- ============================================================
-- Run with p_force_fail = TRUE (expects error message)
CALL sp_transfer_funds(101, 102, 5000.00, TRUE);

-- [Screenshot 3: Verify balances are UNCHANGED -> 101 = 45000.00, 102 = 25000.00]
SELECT * FROM accounts WHERE account_id IN (101, 102);

-- ============================================================
-- TASK 3: SAVEPOINT (Roll back only fee-posting, keep transfer)
-- ============================================================
START TRANSACTION;

UPDATE accounts SET balance = balance - 2000.00 WHERE account_id = 101;
UPDATE accounts SET balance = balance + 2000.00 WHERE account_id = 102;

SAVEPOINT before_fee;

-- Post transfer fee, then decide to roll back only this step
UPDATE accounts SET balance = balance - 50.00 WHERE account_id = 101;
ROLLBACK TO SAVEPOINT before_fee;

COMMIT;

-- [Screenshot 4: Transfer kept (101 = 43000.00, 102 = 27000.00), 50.00 fee undone]
SELECT * FROM accounts WHERE account_id IN (101, 102);