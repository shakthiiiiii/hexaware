USE RetailFulfilmentDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateRetailOrder
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT,
    @OrderNumber INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @OrderNumber = NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @Quantity IS NULL OR @Quantity <= 0
            THROW 50001, 'Order quantity must be greater than zero.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Customer WHERE CustomerID = @CustomerID)
            THROW 50002, 'Customer ID is not valid.', 1;

        DECLARE @UnitPrice DECIMAL(10,2);

        SELECT @UnitPrice = SellingPrice
        FROM dbo.Product WITH (UPDLOCK, ROWLOCK)
        WHERE ProductID = @ProductID
          AND StockQty >= @Quantity;

        IF @UnitPrice IS NULL
            THROW 50003, 'Product is not available or stock is insufficient.', 1;

        INSERT INTO dbo.Orders (CustomerID, OrderDate, OrderStatus)
        VALUES (@CustomerID, CAST(GETDATE() AS DATE), 'Pending');

        SET @OrderNumber = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO dbo.OrderLine (OrderID, ProductID, Quantity, UnitPrice)
        VALUES (@OrderNumber, @ProductID, @Quantity, @UnitPrice);

        UPDATE dbo.Product
        SET StockQty = StockQty - @Quantity
        WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;

        SELECT @OrderNumber AS OrderNumber, 'Order placed successfully' AS Result;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        SET @OrderNumber = NULL;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_CalculateOrderWithTax (@OrderID INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2);

    SELECT @Total = SUM(Quantity * UnitPrice) * 1.18
    FROM dbo.OrderLine
    WHERE OrderID = @OrderID;

    RETURN COALESCE(@Total, 0);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_GetCustomerOrders (@CustomerID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.OrderID,
        o.OrderDate,
        o.OrderStatus,
        COALESCE(SUM(ol.Quantity * ol.UnitPrice), 0) AS OrderAmount,
        COALESCE(SUM(ol.Quantity), 0) AS TotalItems
    FROM dbo.Orders AS o
    LEFT JOIN dbo.OrderLine AS ol ON ol.OrderID = o.OrderID
    WHERE o.CustomerID = @CustomerID
    GROUP BY o.OrderID, o.OrderDate, o.OrderStatus
);
GO

DECLARE @NewOrderNumber INT;

EXEC dbo.usp_CreateRetailOrder
    @CustomerID = 1,
    @ProductID = 102,
    @Quantity = 2,
    @OrderNumber = @NewOrderNumber OUTPUT;

SELECT @NewOrderNumber AS NewOrderNumber;
SELECT dbo.fn_CalculateOrderWithTax(@NewOrderNumber) AS TotalIncludingTax;
SELECT * FROM dbo.fn_GetCustomerOrders(1) ORDER BY OrderDate DESC;
GO

GO
