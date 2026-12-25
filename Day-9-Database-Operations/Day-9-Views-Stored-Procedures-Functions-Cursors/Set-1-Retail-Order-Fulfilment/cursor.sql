USE RetailFulfilmentDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PendingOrderFollowup_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OrderID INT;

    DECLARE order_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT o.OrderID
        FROM dbo.Orders AS o
        WHERE o.OrderStatus = 'Pending'
          AND o.OrderDate < DATEADD(DAY, -3, CAST(GETDATE() AS DATE))
          AND NOT EXISTS (
              SELECT 1 FROM dbo.OrderFollowUp AS f
              WHERE f.OrderID = o.OrderID
          );

    OPEN order_cursor;
    FETCH NEXT FROM order_cursor INTO @OrderID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO dbo.OrderFollowUp (OrderID, Note)
        VALUES (@OrderID, 'Pending for more than three days. Contact the customer.');

        FETCH NEXT FROM order_cursor INTO @OrderID;
    END;

    CLOSE order_cursor;
    DEALLOCATE order_cursor;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PendingOrderFollowup_SetBased
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.OrderFollowUp (OrderID, Note)
    SELECT o.OrderID,
           'Pending for more than three days. Contact the customer.'
    FROM dbo.Orders AS o
    WHERE o.OrderStatus = 'Pending'
      AND o.OrderDate < DATEADD(DAY, -3, CAST(GETDATE() AS DATE))
      AND NOT EXISTS (
          SELECT 1 FROM dbo.OrderFollowUp AS f
          WHERE f.OrderID = o.OrderID
      );
END;
GO

EXEC dbo.usp_PendingOrderFollowup_Cursor;
SELECT * FROM dbo.OrderFollowUp ORDER BY FollowUpID;

GO
