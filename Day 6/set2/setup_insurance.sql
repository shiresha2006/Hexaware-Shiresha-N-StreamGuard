DROP DATABASE IF EXISTS InsurancePolicyDB;
CREATE DATABASE InsurancePolicyDB;
USE InsurancePolicyDB;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    dob         DATE NOT NULL,
    city        VARCHAR(60) NOT NULL
);

CREATE TABLE products (
    product_id   INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(80) NOT NULL,
    category     VARCHAR(50) NOT NULL
);

CREATE TABLE agents (
    agent_id   INT AUTO_INCREMENT PRIMARY KEY,
    agent_name VARCHAR(100) NOT NULL,
    branch     VARCHAR(60) NOT NULL
);

CREATE TABLE policies (
    policy_id     INT AUTO_INCREMENT PRIMARY KEY,
    policy_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id   INT NOT NULL,
    product_id    INT NOT NULL,
    agent_id      INT NOT NULL,
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    status        VARCHAR(20) NOT NULL DEFAULT 'Active',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT,
    FOREIGN KEY (product_id)  REFERENCES products(product_id)   ON DELETE RESTRICT,
    FOREIGN KEY (agent_id)    REFERENCES agents(agent_id)       ON DELETE RESTRICT
);

CREATE TABLE premiums (
    premium_id   INT AUTO_INCREMENT PRIMARY KEY,
    policy_id    INT NOT NULL,
    payment_date DATE NOT NULL,
    amount       DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id) ON DELETE CASCADE
);

CREATE TABLE claims (
    claim_id     INT AUTO_INCREMENT PRIMARY KEY,
    policy_id    INT NOT NULL,
    claim_date   DATE NOT NULL,
    claim_amount DECIMAL(10,2) NOT NULL CHECK (claim_amount >= 0),
    status       VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id) ON DELETE CASCADE
);

INSERT INTO customers (full_name, dob, city) VALUES
('Ananya Verma',   '1998-05-14', 'Chennai'),
('Rohan Deshmukh', '1986-09-22', 'Pune'),
('Meera Nair',     '1974-02-10', 'Kochi'),
('Suresh Babu',    '1960-11-30', 'Hyderabad'),
('Kavya Reddy',    '1995-07-19', 'Bengaluru');

INSERT INTO products (product_name, category) VALUES
('Term Life Gold',   'Life'),
('Health Shield',    'Health'),
('Motor Protect',    'Motor'),
('Home Safe Plus',   'Property');

INSERT INTO agents (agent_name, branch) VALUES
('Vikram Sethi',  'Chennai'),
('Neha Kulkarni', 'Pune'),
('Arvind Rao',    'Bengaluru'),
('Priya Menon',   'Kochi'),
('Deepak Joshi',  'Hyderabad'),
('Kiran Patel',   'Mumbai');

INSERT INTO policies (policy_number, customer_id, product_id, agent_id, start_date, end_date, status) VALUES
('POL-2026-1001', 1, 1, 1, '2026-10-05', '2027-10-04', 'Active'),
('POL-2026-1002', 1, 2, 1, '2026-10-20', '2027-10-19', 'Active'),
('POL-2026-1003', 2, 2, 2, '2026-01-10', '2027-01-09', 'Active'),
('POL-2026-1004', 2, 3, 3, '2026-11-01', '2027-10-31', 'Active'),
('POL-2026-1005', 3, 3, 4, '2026-01-15', '2027-01-14', 'Active'),
('POL-2026-1006', 4, 4, 5, '2026-11-12', '2027-11-11', 'Active'),
('POL-2026-1007', 5, 1, 6, '2026-12-02', '2027-12-01', 'Active'),
('POL-2025-0999', 3, 2, 2, '2025-05-01', '2026-04-30', 'Expired');

INSERT INTO premiums (policy_id, payment_date, amount) VALUES
(1, '2026-10-05', 18000.00),
(2, '2026-10-20', 12000.00),
(3, '2026-01-10', 15000.00),
(4, '2026-11-01', 10000.00),
(5, '2026-01-15',  8000.00),
(6, '2026-11-12', 22000.00),
(7, '2026-12-02', 20000.00),
(8, '2025-05-01', 14000.00);

INSERT INTO claims (policy_id, claim_date, claim_amount, status) VALUES
(2, '2026-11-10',  9000.00, 'Approved'),
(3, '2026-08-18', 12000.00, 'Settled'),
(5, '2026-09-25',  6000.00, 'Approved'),
(6, '2026-12-05', 15000.00, 'Pending');