DROP DATABASE IF EXISTS BankBranchDB;
CREATE DATABASE BankBranchDB;
USE BankBranchDB;

CREATE TABLE Branches (
    branch_id   INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(80) NOT NULL UNIQUE,
    branch_city VARCHAR(60) NOT NULL
);

CREATE TABLE RelationshipManagers (
    rm_id     INT AUTO_INCREMENT PRIMARY KEY,
    rm_name   VARCHAR(100) NOT NULL,
    branch_id INT NOT NULL,
    CONSTRAINT FK_RM_Branch FOREIGN KEY (branch_id)
        REFERENCES Branches(branch_id) ON DELETE RESTRICT
);

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    address     VARCHAR(150) NOT NULL
);

CREATE TABLE AccountTypes (
    account_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name       VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE Accounts (
    account_id      INT AUTO_INCREMENT PRIMARY KEY,
    account_number  VARCHAR(20) NOT NULL UNIQUE,
    customer_id     INT NOT NULL,
    branch_id       INT NOT NULL,
    rm_id           INT NOT NULL,
    account_type_id INT NOT NULL,
    balance         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    opened_date     DATE NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT CK_Savings_NonNegative CHECK (account_type_id <> 1 OR balance >= 0),
    CONSTRAINT FK_Acc_Customer FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id) ON DELETE RESTRICT,
    CONSTRAINT FK_Acc_Branch FOREIGN KEY (branch_id)
        REFERENCES Branches(branch_id) ON DELETE RESTRICT,
    CONSTRAINT FK_Acc_RM FOREIGN KEY (rm_id)
        REFERENCES RelationshipManagers(rm_id) ON DELETE RESTRICT,
    CONSTRAINT FK_Acc_Type FOREIGN KEY (account_type_id)
        REFERENCES AccountTypes(account_type_id) ON DELETE RESTRICT
);

CREATE TABLE Transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id     INT NOT NULL,
    txn_text       VARCHAR(200) NOT NULL,
    txn_date       DATETIME NOT NULL DEFAULT NOW(),
    CONSTRAINT FK_Txn_Account FOREIGN KEY (account_id)
        REFERENCES Accounts(account_id) ON DELETE CASCADE
);