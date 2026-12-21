DROP DATABASE IF EXISTS TelecomDB;
CREATE DATABASE TelecomDB;
USE TelecomDB;

CREATE TABLE plans (
    plan_id       INT AUTO_INCREMENT PRIMARY KEY,
    plan_name     VARCHAR(60) NOT NULL UNIQUE,
    monthly_fee   DECIMAL(10,2) NOT NULL CHECK (monthly_fee >= 0),
    data_limit_gb DECIMAL(6,2) NOT NULL CHECK (data_limit_gb >= 0)
);

CREATE TABLE subscribers (
    subscriber_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    circle        VARCHAR(50) NOT NULL,
    plan_id       INT NOT NULL,
    join_date     DATE NOT NULL,
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id) ON DELETE RESTRICT
);

CREATE TABLE call_records (
    record_id     INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    call_date     DATE NOT NULL,
    duration_mins INT NOT NULL CHECK (duration_mins >= 0),
    data_used_gb  DECIMAL(6,2) NOT NULL CHECK (data_used_gb >= 0),
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id) ON DELETE CASCADE
);

CREATE TABLE invoices (
    invoice_id    INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    billing_month VARCHAR(7) NOT NULL,
    due_date      DATE NOT NULL,
    amount        DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    status        VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id) ON DELETE CASCADE
);

INSERT INTO plans (plan_name, monthly_fee, data_limit_gb) VALUES
('Basic 299',       299.00,  10.00),
('Standard 499',    499.00,  30.00),
('Pro 799',         799.00,  75.00),
('Unlimited 1199', 1199.00, 200.00);

INSERT INTO subscribers (full_name, circle, plan_id, join_date) VALUES
('Arjun Rao',      'Chennai',   3, '2026-01-10'),
('Priya Sharma',   'Bengaluru', 2, '2026-02-14'),
('Vikram Menon',   'Chennai',   1, '2026-03-05'),
('Divya Iyer',     'Mumbai',    4, '2026-04-12'),
('Karthik Nair',   'Kochi',     2, '2026-05-01'),
('Sneha Reddy',    'Hyderabad', 3, '2026-06-18'),
('Rohan Verma',    'Delhi',     1, '2026-07-09'),
('Meera Krishnan', 'Chennai',   2, '2026-08-21'),
('Aditya Joshi',   'Mumbai',    3, '2026-09-11'),
('Neha Kulkarni',  'Pune',      4, '2026-09-25'),
('Suresh Babu',    'Hyderabad', 1, '2026-10-02'),
('Kavya Das',      'Bengaluru', 2, '2026-10-15');

INSERT INTO call_records (subscriber_id, call_date, duration_mins, data_used_gb) VALUES
(1,  '2026-11-05', 120,  45.00),
(1,  '2026-12-03',  80,  40.00),
(2,  '2026-11-10',  90,  20.00),
(2,  '2026-12-08',  60,  15.00),
(3,  '2026-12-02',  50,  12.50),
(4,  '2026-12-05', 300, 180.00),
(5,  '2026-12-06', 110,  22.00),
(6,  '2026-12-09', 140,  60.00),
(7,  '2026-12-10',  40,   8.00),
(8,  '2026-12-11', 130,  28.00),
(9,  '2026-12-12', 160,  50.00),
(10, '2026-12-14', 250, 110.00);
-- Note: Subscribers 11 (Suresh Babu) and 12 (Kavya Das) intentionally have NO usage rows.

INSERT INTO invoices (subscriber_id, billing_month, due_date, amount, status) VALUES
(1,  '2026-10', '2026-11-05',  799.00, 'Paid'),
(2,  '2026-10', '2026-11-05',  499.00, 'Unpaid'),
(3,  '2026-10', '2026-11-10',  299.00, 'Unpaid'),
(4,  '2026-11', '2026-12-01', 1199.00, 'Paid'),
(5,  '2026-11', '2026-12-01',  499.00, 'Unpaid'),
(6,  '2026-11', '2026-12-10',  799.00, 'Unpaid'),
(7,  '2026-12', '2026-12-25',  299.00, 'Pending'),
(8,  '2026-12', '2026-12-25',  499.00, 'Paid'),
(9,  '2026-12', '2026-12-28',  799.00, 'Pending'),
(10, '2026-12', '2026-12-28', 1199.00, 'Paid');