CREATE DATABASE HospitalDB;
GO
USE HospitalDB;
GO

CREATE TABLE wards (
    WardID INT IDENTITY(1,1) PRIMARY KEY,
    WardName VARCHAR(60) UNIQUE NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0)
);

CREATE TABLE admissions (
    AdmissionID INT IDENTITY(1,1) PRIMARY KEY,
    WardID INT NOT NULL REFERENCES wards(WardID),
    PatientName VARCHAR(100) NOT NULL,
    AdmissionStatus VARCHAR(20) NOT NULL CHECK (AdmissionStatus IN ('Admitted','Discharged')),
    AdmittedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE admission_audit (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    AdmissionID INT NULL,
    WardID INT NULL,
    PatientName VARCHAR(100) NULL,
    ActionType VARCHAR(10) NOT NULL,
    ChangedBy VARCHAR(128) NOT NULL,
    ChangedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

INSERT INTO wards (WardName, Capacity) VALUES
('ICU', 2),
('General', 5);

INSERT INTO admissions (WardID, PatientName, AdmissionStatus) VALUES
(1, 'Patient A', 'Admitted'),
(2, 'Patient B', 'Admitted');
GO