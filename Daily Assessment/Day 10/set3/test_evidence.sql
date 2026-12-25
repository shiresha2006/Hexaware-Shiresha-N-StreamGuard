USE HospitalDB;
GO

-- ICU currently has 1/2 beds occupied.
-- Inserting 2 more patients into ICU will bring it to 3/2 (exceeds capacity).
BEGIN TRY
    INSERT INTO dbo.admissions (WardID, PatientName, AdmissionStatus) VALUES
    (1, 'Patient C', 'Admitted'),  -- Would make 2/2 (OK)
    (1, 'Patient D', 'Admitted');  -- Would make 3/2 (Exceeds capacity!)
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;

-- Verify rollback: neither Patient C nor Patient D was inserted
SELECT * FROM dbo.admissions;
SELECT * FROM dbo.admission_audit;
GO