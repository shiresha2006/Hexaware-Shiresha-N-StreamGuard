USE InsuranceDB;
GO

-- Cursor version
DECLARE @PolicyID INT;
DECLARE @PolicyNumber VARCHAR(30);

DECLARE lapsed_cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT PolicyID, PolicyNumber
    FROM Policies
    WHERE Status = 'Active'
      AND RenewalDueDate < CAST(GETDATE() AS DATE);

OPEN lapsed_cur;
FETCH NEXT FROM lapsed_cur INTO @PolicyID, @PolicyNumber;

WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE Policies SET Status = 'Lapsed' WHERE PolicyID = @PolicyID;

    INSERT INTO PolicyAuditLog (PolicyID, Action, Details)
    VALUES (@PolicyID, 'LAPSED', CONCAT('Policy ', @PolicyNumber, ' marked Lapsed via cursor'));

    FETCH NEXT FROM lapsed_cur INTO @PolicyID, @PolicyNumber;
END;

CLOSE lapsed_cur;
DEALLOCATE lapsed_cur;
GO

-- Set-based rewrite using OUTPUT clause
DECLARE @UpdatedPolicies TABLE (PolicyID INT, PolicyNumber VARCHAR(30));

UPDATE Policies
SET Status = 'Lapsed'
OUTPUT inserted.PolicyID, inserted.PolicyNumber INTO @UpdatedPolicies
WHERE Status = 'Active'
  AND RenewalDueDate < CAST(GETDATE() AS DATE);

INSERT INTO PolicyAuditLog (PolicyID, Action, Details)
SELECT PolicyID, 'LAPSED', CONCAT('Policy ', PolicyNumber, ' marked Lapsed via set-based update')
FROM @UpdatedPolicies;
GO