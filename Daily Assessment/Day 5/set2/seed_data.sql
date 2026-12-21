
USE BankBranchDB;

-- Task 3: DROP vs TRUNCATE vs DELETE (Identity & Rollback Test)

CREATE TABLE TestLog (
    id INT AUTO_INCREMENT PRIMARY KEY,
    note VARCHAR(50)
);

-- 1. DELETE: supports WHERE, supports ROLLBACK, does NOT reset AUTO_INCREMENT

INSERT INTO TestLog (note)
VALUES ('Row 1'), ('Row 2');

START TRANSACTION;

DELETE FROM TestLog WHERE id = 2;

ROLLBACK;

SELECT * FROM TestLog;

DELETE FROM TestLog;

INSERT INTO TestLog (note)
VALUES ('After DELETE');

SELECT * FROM TestLog;

-- id continues at 3 (NOT reset)

-- 2. TRUNCATE: removes all rows and RESETS AUTO_INCREMENT

TRUNCATE TABLE TestLog;

SELECT * FROM TestLog;

INSERT INTO TestLog (note)
VALUES ('After TRUNCATE');

SELECT * FROM TestLog;

-- id resets back to 1

-- 3. DROP: removes table structure and data

DROP TABLE TestLog;


-- Task 4: Seed Data for BankBranchDB

INSERT INTO Branches (branch_name, branch_city) VALUES
('Anna Nagar', 'Chennai'),
('Adyar', 'Chennai'),
('Indiranagar', 'Bengaluru');

INSERT INTO RelationshipManagers (rm_name, branch_id) VALUES
('Karthik Subramanian', 1),
('Meena Krishnan', 2),
('Rohan Nair', 3);

INSERT INTO Customers (full_name, address) VALUES
('Arjun Rao', '12 2nd Ave, Anna Nagar, Chennai'),
('Priya Sharma', '45 Gandhi Rd, Adyar, Chennai'),
('Vikram Menon', '78 100ft Rd, Indiranagar, Bengaluru'),
('Divya Iyer', '9 Luz Church Rd, Mylapore, Chennai');

INSERT INTO AccountTypes (type_name) VALUES
('Savings'),
('Current'),
('Fixed Deposit');

INSERT INTO Accounts
(account_number, customer_id, branch_id, rm_id, account_type_id, balance, opened_date, status)
VALUES
('ACC10001', 1, 1, 1, 1, 75000.00, '2026-10-12', 'Active'),
('ACC10002', 2, 2, 2, 1, 125000.00, '2026-11-05', 'Active'),
('ACC10003', 3, 3, 3, 2, -5000.00, '2026-11-20', 'Active'),
('ACC10004', 4, 1, 1, 3, 250000.00, '2026-12-01', 'Active'),
('ACC10005', 1, 1, 1, 1, 18000.00, '2026-06-15', 'Active');

INSERT INTO Transactions (account_id, txn_text, txn_date) VALUES
(1, 'Initial cash deposit 75000', '2026-10-12 10:15:00'),
(2, 'NEFT transfer received 125000', '2026-11-05 14:30:00'),
(3, 'Overdraft withdrawal 5000', '2026-11-22 11:00:00'),
(4, 'FD booking 250000', '2026-12-01 09:45:00');


-- Update and Delete (Before/After Verification)

SELECT customer_id, full_name, address
FROM Customers
WHERE customer_id = 1;

UPDATE Customers
SET address = '99 Shanti Colony, Anna Nagar, Chennai'
WHERE customer_id = 1;

SELECT customer_id, full_name, address
FROM Customers
WHERE customer_id = 1;

SELECT account_number, balance, status
FROM Accounts
WHERE account_number = 'ACC10005';

DELETE FROM Accounts
WHERE account_number = 'ACC10005';

SELECT account_number, balance, status
FROM Accounts;


-- Filter Query: AND, OR, IN, BETWEEN

SELECT account_number, branch_id, account_type_id,
       balance, opened_date, status
FROM Accounts
WHERE opened_date BETWEEN '2026-10-01' AND '2026-12-31'
  AND balance > 50000
  AND branch_id IN (1, 2)
  AND (account_type_id = 1 OR account_type_id = 3);
