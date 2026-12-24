CREATE DATABASE TelecomDB;
GO
USE TelecomDB;
GO

CREATE TABLE Plans (
    PlanID INT IDENTITY(1,1) PRIMARY KEY,
    PlanName VARCHAR(80) NOT NULL,
    PlanAmount DECIMAL(10,2) NOT NULL,
    ValidityDays INT NOT NULL
);

CREATE TABLE Subscribers (
    SubscriberID INT IDENTITY(1,1) PRIMARY KEY,
    PhoneNumber VARCHAR(20) UNIQUE NOT NULL,
    FullName VARCHAR(100) NOT NULL,
    AccountType VARCHAR(15) NOT NULL CHECK (AccountType IN ('Prepaid','Postpaid')),
    Balance DECIMAL(10,2) NOT NULL DEFAULT 0,
    ValidityEndDate DATE NULL
);

CREATE TABLE RechargeHistory (
    RechargeID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriberID INT NOT NULL REFERENCES Subscribers(SubscriberID),
    PlanID INT NOT NULL REFERENCES Plans(PlanID),
    Amount DECIMAL(10,2) NOT NULL,
    RechargeDate DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE Notifications (
    NotificationID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriberID INT NOT NULL REFERENCES Subscribers(SubscriberID),
    Message VARCHAR(255) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

-- Seed data
INSERT INTO Plans (PlanName, PlanAmount, ValidityDays) VALUES
('Basic 28D', 199.00, 28),
('Standard 56D', 399.00, 56),
('Annual 365D', 2999.00, 365);

INSERT INTO Subscribers (PhoneNumber, FullName, AccountType, Balance, ValidityEndDate) VALUES
('9800000001', 'Karthik S', 'Prepaid', 35.00, DATEADD(DAY, 5, CAST(GETDATE() AS DATE))),
('9800000002', 'Divya M', 'Prepaid', 150.00, DATEADD(DAY, 20, CAST(GETDATE() AS DATE))),
('9800000003', 'Arjun P', 'Prepaid', 20.00, DATEADD(DAY, 2, CAST(GETDATE() AS DATE))),
('9800000004', 'Sneha R', 'Postpaid', 0.00, NULL);

INSERT INTO RechargeHistory (SubscriberID, PlanID, Amount, RechargeDate) VALUES
(1, 1, 199.00, DATEADD(DAY, -23, SYSDATETIME())),
(2, 2, 399.00, DATEADD(DAY, -36, SYSDATETIME())),
(3, 1, 199.00, DATEADD(DAY, -26, SYSDATETIME()));
GO