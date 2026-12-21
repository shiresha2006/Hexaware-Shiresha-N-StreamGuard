DROP DATABASE IF EXISTS BankLoanDB;
CREATE DATABASE BankLoanDB;
USE BankLoanDB;

CREATE TABLE branches (
    branch_id   INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(80) NOT NULL UNIQUE,
    city        VARCHAR(50) NOT NULL
);

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(80) NOT NULL,
    city        VARCHAR(50) NOT NULL,
    credit_score INT NOT NULL CHECK (credit_score BETWEEN 300 AND 900)
);

CREATE TABLE loans (
    loan_id             INT AUTO_INCREMENT PRIMARY KEY,
    customer_id         INT NOT NULL,
    branch_id           INT NOT NULL,
    guarantor_id        INT NULL,
    loan_type           VARCHAR(40) NOT NULL,
    principal_amount    DECIMAL(12,2) NOT NULL CHECK (principal_amount > 0),
    start_date          DATE NOT NULL,
    overdue_instalments INT NOT NULL DEFAULT 0 CHECK (overdue_instalments >= 0),
    status              VARCHAR(20) NOT NULL DEFAULT 'Active',
    FOREIGN KEY (customer_id)  REFERENCES customers(customer_id) ON DELETE RESTRICT,
    FOREIGN KEY (branch_id)    REFERENCES branches(branch_id)   ON DELETE RESTRICT,
    FOREIGN KEY (guarantor_id) REFERENCES customers(customer_id) ON DELETE SET NULL
);

CREATE TABLE repayments (
    repayment_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id      INT NOT NULL,
    payment_date DATE NOT NULL,
    amount_paid  DECIMAL(12,2) NOT NULL CHECK (amount_paid > 0),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE CASCADE
);

INSERT INTO branches (branch_name, city) VALUES
('Anna Nagar Branch',  'Chennai'),
('Indiranagar Branch', 'Bengaluru'),
('Bandra Branch',      'Mumbai'),
('Connaught Branch',   'Delhi'); -- No loans (for Q4)

INSERT INTO customers (full_name, city, credit_score) VALUES
('Arjun Rao',    'Chennai',   780),
('Priya Sharma', 'Bengaluru', 720),
('Vikram Menon', 'Mumbai',    640),
('Divya Iyer',   'Chennai',   810),
('Karthik Nair', 'Bengaluru', 690),
('Sneha Reddy',  'Mumbai',    750); -- Guarantor only / no loan

INSERT INTO loans (customer_id, branch_id, guarantor_id, loan_type, principal_amount, start_date, overdue_instalments, status) VALUES
(1, 1, 2, 'Home Loan',     5000000.00, '2025-01-10', 0, 'Active'),
(1, 2, 4, 'Car Loan',       800000.00, '2025-06-15', 1, 'Active'),
(2, 2, 1, 'Personal Loan',  400000.00, '2025-03-20', 4, 'Active'),
(3, 3, 6, 'Business Loan', 2500000.00, '2024-11-05', 5, 'Active'),
(3, 1, 1, 'Personal Loan',  300000.00, '2025-08-01', 0, 'Active'),
(4, 1, 2, 'Education Loan',1200000.00, '2025-02-14', 0, 'Active'),
(5, 2, 3, 'Home Loan',     3500000.00, '2024-09-12', 4, 'Active');

INSERT INTO repayments (loan_id, payment_date, amount_paid) VALUES
(1, '2026-11-10', 45000.00),
(1, '2026-12-10', 45000.00),
(2, '2026-11-15', 18000.00),
(3, '2026-08-10', 12000.00), -- > 60 days old (from 2026-12-21)
(4, '2026-07-05', 60000.00), -- > 60 days old
(5, '2026-12-01', 10000.00),
(6, '2026-12-05', 22000.00);
-- Note: Loan 7 (Karthik Nair) has NO repayments at all.