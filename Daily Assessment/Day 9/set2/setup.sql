CREATE DATABASE InsuranceDB;
GO
USE InsuranceDB;
GO

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(120) NOT NULL,
    SSN_TaxID VARCHAR(30) NOT NULL,     -- Sensitive (to hide)
    Phone VARCHAR(20) NOT NULL          -- Sensitive (to hide)
);

CREATE TABLE Agents (
    AgentID INT IDENTITY(1,1) PRIMARY KEY,
    AgentName VARCHAR(100) NOT NULL
);

CREATE TABLE Policies (
    PolicyID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyNumber VARCHAR(30) UNIQUE NOT NULL,
    CustomerID INT NOT NULL REFERENCES Customers(CustomerID),
    AgentID INT NOT NULL REFERENCES Agents(AgentID),
    BasePremium DECIMAL(12,2) NOT NULL,
    NoClaimYears INT NOT NULL DEFAULT 0,
    Status VARCHAR(20) NOT NULL CHECK (Status IN ('Active','Lapsed','Cancelled')),
    RenewalDueDate DATE NOT NULL
);

CREATE TABLE Claims (
    ClaimID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT NOT NULL REFERENCES Policies(PolicyID),
    ClaimStatus VARCHAR(20) NOT NULL CHECK (ClaimStatus IN ('Pending','Approved','Rejected'))
);

CREATE TABLE PolicyAuditLog (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT NOT NULL REFERENCES Policies(PolicyID),
    Action VARCHAR(50) NOT NULL,
    Details VARCHAR(255) NOT NULL,
    LoggedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

-- Seed data
INSERT INTO Customers (FullName, Email, SSN_TaxID, Phone) VALUES
('Priya Sharma', 'priya@example.com', 'PAN-ABCDE1234F', '9876543210'),
('Vikram Rao', 'vikram@example.com', 'PAN-FGHIJ5678K', '9123456780');

INSERT INTO Agents (AgentName) VALUES ('Anil Kumar'), ('Meera Joshi');

INSERT INTO Policies (PolicyNumber, CustomerID, AgentID, BasePremium, NoClaimYears, Status, RenewalDueDate) VALUES
('POL-101', 1, 1, 12000.00, 3, 'Active', DATEADD(DAY, 15, CAST(GETDATE() AS DATE))),
('POL-102', 2, 1, 15000.00, 0, 'Active', DATEADD(DAY, -10, CAST(GETDATE() AS DATE))),
('POL-103', 1, 2, 20000.00, 2, 'Active', DATEADD(DAY, 45, CAST(GETDATE() AS DATE)));

INSERT INTO Claims (PolicyID, ClaimStatus) VALUES
(3, 'Pending');
GO