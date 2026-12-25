-- Practice project | Set-3-Store-Inventory-Reservation
-- Transaction and reporting exercises

-- Set 3: Retail Inventory Reservation
IF DB_ID('RetailReservationDB') IS NULL
    CREATE DATABASE RetailReservationDB;
GO
USE RetailReservationDB;
GO

DROP TABLE IF EXISTS dbo.OrderLines;
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.Products;
GO

CREATE TABLE dbo.Products
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(60) NOT NULL,
    Category VARCHAR(30) NOT NULL,
    Stock INT NOT NULL CHECK (Stock >= 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0)
);

CREATE TABLE dbo.Orders
(
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(60) NOT NULL,
    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    OrderStatus VARCHAR(15) NOT NULL CHECK (OrderStatus IN ('RESERVED', 'CANCELLED'))
);

CREATE TABLE dbo.OrderLines
(
    OrderLineID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),
    FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO

INSERT INTO dbo.Products VALUES
(1, 'Laptop', 'Electronics', 10, 55000),
(2, 'Mouse', 'Electronics', 30, 700),
(3, 'Keyboard', 'Electronics', 8, 1200),
(4, 'Chair', 'Furniture', 15, 4500),
(5, 'Desk', 'Furniture', 4, 9000),
(6, 'Lamp', 'Furniture', 20, 800);

-- Task 1A: Successful stock reservation.
DECLARE @orderIDValue INT;
BEGIN TRY
    BEGIN TRANSACTION;

    IF (SELECT Stock FROM dbo.Products WHERE ProductID = 1) < 2
        THROW 53001, 'Not enough Laptop stock.', 1;
    IF (SELECT Stock FROM dbo.Products WHERE ProductID = 2) < 3
        THROW 53002, 'Not enough Mouse stock.', 1;

    UPDATE dbo.Products SET Stock = Stock - 2 WHERE ProductID = 1 AND Stock >= 2;
    IF @@rOWCOUNTValue = 0 THROW 53003, 'Laptop stock changed; reservation stopped.', 1;

    UPDATE dbo.Products SET Stock = Stock - 3 WHERE ProductID = 2 AND Stock >= 3;
    IF @@rOWCOUNTValue = 0 THROW 53004, 'Mouse stock changed; reservation stopped.', 1;

    INSERT INTO dbo.Orders(CustomerName, OrderStatus) VALUES ('Kavi', 'RESERVED');
    SET @orderIDValue = SCOPE_IDENTITY();

    INSERT INTO dbo.OrderLines(OrderID, ProductID, Quantity, UnitPrice)
    VALUES (@orderIDValue, 1, 2, 55000), (@orderIDValue, 2, 3, 700);

    COMMIT TRANSACTION;
    PRINT 'Order reserved successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('Reservation failed: ', ERROR_MESSAGE());
END CATCH;
GO

-- Task 1B: Deliberate insufficient-stock failure after the first stock update.
SELECT ProductID, Stock INTO #StockBefore
FROM dbo.Products WHERE ProductID IN (3, 5);

DECLARE @failedOrderIDValue INT;
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Products SET Stock = Stock - 2
    WHERE ProductID = 3 AND Stock >= 2;
    IF @@rOWCOUNTValue = 0 THROW 53010, 'Keyboard stock is insufficient.', 1;

    -- Desk has only 4 in stock; requesting 10 deliberately fails.
    UPDATE dbo.Products SET Stock = Stock - 10
    WHERE ProductID = 5 AND Stock >= 10;
    IF @@rOWCOUNTValue = 0 THROW 53011, 'Insufficient Desk stock.', 1;

    INSERT INTO dbo.Orders(CustomerName, OrderStatus) VALUES ('Test Customer', 'RESERVED');
    SET @failedOrderIDValue = SCOPE_IDENTITY();
    INSERT INTO dbo.OrderLines(OrderID, ProductID, Quantity, UnitPrice)
    VALUES (@failedOrderIDValue, 3, 2, 1200), (@failedOrderIDValue, 5, 10, 9000);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('Expected reservation rollback: ', ERROR_MESSAGE());
END CATCH;

SELECT P.ProductID, B.Stock AS StockBefore, P.Stock AS StockAfter,
       CASE WHEN P.Stock = B.Stock THEN 'STOCK RESTORED'
            ELSE 'CHECK REQUIRED' END AS RollbackResult
FROM dbo.Products P
JOIN #StockBefore B ON P.ProductID = B.ProductID;

SELECT * FROM dbo.Orders ORDER BY OrderID;
SELECT * FROM dbo.OrderLines ORDER BY OrderLineID;
DROP TABLE #StockBefore;
GO
