USE HospitalDB;
GO

-- Task 1: AFTER INSERT, UPDATE trigger that blocks admissions if a ward exceeds capacity
CREATE OR ALTER TRIGGER dbo.trg_admissions_check_capacity
ON dbo.admissions
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM (
            SELECT DISTINCT WardID
            FROM inserted
            WHERE AdmissionStatus = 'Admitted'
        ) affected
        INNER JOIN dbo.wards w ON affected.WardID = w.WardID
        INNER JOIN dbo.admissions a
            ON a.WardID = w.WardID AND a.AdmissionStatus = 'Admitted'
        GROUP BY w.WardID, w.Capacity
        HAVING COUNT(a.AdmissionID) > w.Capacity
    )
    BEGIN
        THROW 53001, 'Admission blocked: Ward has reached maximum bed capacity.', 1;
    END;
END;
GO

-- Task 2: AFTER INSERT, UPDATE, DELETE audit trigger
CREATE OR ALTER TRIGGER dbo.trg_admissions_audit
ON dbo.admissions
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT
    INSERT INTO dbo.admission_audit (AdmissionID, WardID, PatientName, ActionType, ChangedBy)
    SELECT i.AdmissionID, i.WardID, i.PatientName, 'INSERT', SUSER_SNAME()
    FROM inserted i
    LEFT JOIN deleted d ON i.AdmissionID = d.AdmissionID
    WHERE d.AdmissionID IS NULL;

    -- UPDATE
    INSERT INTO dbo.admission_audit (AdmissionID, WardID, PatientName, ActionType, ChangedBy)
    SELECT i.AdmissionID, i.WardID, i.PatientName, 'UPDATE', SUSER_SNAME()
    FROM inserted i
    INNER JOIN deleted d ON i.AdmissionID = d.AdmissionID;

    -- DELETE
    INSERT INTO dbo.admission_audit (AdmissionID, WardID, PatientName, ActionType, ChangedBy)
    SELECT d.AdmissionID, d.WardID, d.PatientName, 'DELETE', SUSER_SNAME()
    FROM deleted d
    LEFT JOIN inserted i ON d.AdmissionID = i.AdmissionID
    WHERE i.AdmissionID IS NULL;
END;
GO