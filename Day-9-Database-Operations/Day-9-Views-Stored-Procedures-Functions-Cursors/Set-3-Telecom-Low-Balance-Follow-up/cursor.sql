USE TelecomDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AddLowBalanceNotifications_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SubscriberID INT;

    DECLARE low_balance_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT s.SubscriberID
        FROM dbo.Subscriber AS s
        WHERE s.SubscriberType = 'Prepaid'
          AND s.Balance < 50
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.NotificationLog AS n
              WHERE n.SubscriberID = s.SubscriberID
                AND CAST(n.CreatedAt AS DATE) = CAST(GETDATE() AS DATE)
                AND n.MessageText = 'Your balance is below 50. Please recharge.'
          );

    OPEN low_balance_cursor;
    FETCH NEXT FROM low_balance_cursor INTO @SubscriberID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO dbo.NotificationLog (SubscriberID, MessageText)
        VALUES (@SubscriberID, 'Your balance is below 50. Please recharge.');

        FETCH NEXT FROM low_balance_cursor INTO @SubscriberID;
    END;

    CLOSE low_balance_cursor;
    DEALLOCATE low_balance_cursor;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AddLowBalanceNotifications_SetBased
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.NotificationLog (SubscriberID, MessageText)
    SELECT s.SubscriberID, 'Your balance is below 50. Please recharge.'
    FROM dbo.Subscriber AS s
    WHERE s.SubscriberType = 'Prepaid'
      AND s.Balance < 50
      AND NOT EXISTS (
          SELECT 1
          FROM dbo.NotificationLog AS n
          WHERE n.SubscriberID = s.SubscriberID
            AND CAST(n.CreatedAt AS DATE) = CAST(GETDATE() AS DATE)
            AND n.MessageText = 'Your balance is below 50. Please recharge.'
      );
END;
GO

SET STATISTICS TIME ON;
EXEC dbo.usp_AddLowBalanceNotifications_Cursor;
SET STATISTICS TIME OFF;
GO


SELECT * FROM dbo.NotificationLog ORDER BY NotificationID;
GO
