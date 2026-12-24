USE TelecomDB;
GO

SET STATISTICS TIME ON;
SET NOCOUNT ON;

-- 1. Cursor approach
DECLARE @SubID INT;
DECLARE @Balance DECIMAL(10,2);
DECLARE @StartCursor DATETIME2 = SYSDATETIME();

DECLARE lowbal_cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT SubscriberID, Balance
    FROM Subscribers
    WHERE AccountType = 'Prepaid'
      AND Balance < 50;

OPEN lowbal_cur;
FETCH NEXT FROM lowbal_cur INTO @SubID, @Balance;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO Notifications (SubscriberID, Message)
    VALUES (@SubID, CONCAT('Low balance alert: ', @Balance, ' units remaining.'));

    FETCH NEXT FROM lowbal_cur INTO @SubID, @Balance;
END;

CLOSE lowbal_cur;
DEALLOCATE lowbal_cur;

SELECT DATEDIFF(MICROSECOND, @StartCursor, SYSDATETIME()) AS CursorElapsedMicroseconds;

-- 2. Set-based approach
DECLARE @StartSet DATETIME2 = SYSDATETIME();

INSERT INTO Notifications (SubscriberID, Message)
SELECT SubscriberID, CONCAT('Low balance alert: ', Balance, ' units remaining.')
FROM Subscribers
WHERE AccountType = 'Prepaid'
  AND Balance < 50;

SELECT DATEDIFF(MICROSECOND, @StartSet, SYSDATETIME()) AS SetBasedElapsedMicroseconds;

SET STATISTICS TIME OFF;
GO