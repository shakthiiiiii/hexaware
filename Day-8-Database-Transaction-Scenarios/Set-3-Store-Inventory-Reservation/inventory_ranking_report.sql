-- Practice project | Set-3-Store-Inventory-Reservation
-- Transaction and reporting exercises

USE RetailReservationDB;
GO

-- Sales data for multiple products, categories and months.
DROP TABLE IF EXISTS dbo.MonthlySales;
CREATE TABLE dbo.MonthlySales
(
    SalesID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    SalesMonth DATE NOT NULL,
    QuantitySold INT NOT NULL CHECK (QuantitySold >= 0),
    FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);

INSERT INTO dbo.MonthlySales(ProductID, SalesMonth, QuantitySold) VALUES
(1, '2026-01-01', 12), (1, '2026-02-01', 15), (1, '2026-03-01', 18),
(2, '2026-01-01', 30), (2, '2026-02-01', 25), (2, '2026-03-01', 35),
(3, '2026-01-01', 20), (3, '2026-02-01', 22), (3, '2026-03-01', 19),
(4, '2026-01-01', 10), (4, '2026-02-01', 12), (4, '2026-03-01', 14),
(5, '2026-01-01', 8),  (5, '2026-02-01', 9),  (5, '2026-03-01', 11),
(6, '2026-01-01', 16), (6, '2026-02-01', 13), (6, '2026-03-01', 17);
GO

-- Task 2: Correlated subquery - compare each product with its category average stock.
SELECT P.ProductID, P.ProductName, P.Category, P.Stock
FROM dbo.Products P
WHERE P.Stock <
(
    SELECT AVG(CAST(P2.Stock AS DECIMAL(10,2)))
    FROM dbo.Products P2
    WHERE P2.Category = P.Category
);
GO

-- Task 3: CTE sales report; ROW_NUMBER ranks products by total sales in each category.
;WITH ProductSales AS
(
    SELECT P.ProductID, P.ProductName, P.Category,
           SUM(MS.QuantitySold) AS TotalUnitsSold
    FROM dbo.Products P
    JOIN dbo.MonthlySales MS ON P.ProductID = MS.ProductID
    GROUP BY P.ProductID, P.ProductName, P.Category
),
RankedProducts AS
(
    SELECT ProductID, ProductName, Category, TotalUnitsSold,
           ROW_NUMBER() OVER
           (
               PARTITION BY Category
               ORDER BY TotalUnitsSold DESC, ProductID
           ) AS SalesRowNumber
    FROM ProductSales
)
SELECT ProductID, ProductName, Category, TotalUnitsSold, SalesRowNumber
FROM RankedProducts
WHERE SalesRowNumber <= 3
ORDER BY Category, SalesRowNumber;
GO

-- Task 4: LEAD and LAG show next and previous month's units for each product.
;WITH MonthlyProductSales AS
(
    SELECT P.ProductID, P.ProductName, P.Category,
           MS.SalesMonth, MS.QuantitySold
    FROM dbo.MonthlySales MS
    JOIN dbo.Products P ON MS.ProductID = P.ProductID
)
SELECT ProductID, ProductName, Category, SalesMonth, QuantitySold,
       LAG(QuantitySold) OVER
           (PARTITION BY ProductID ORDER BY SalesMonth) AS PreviousMonthSales,
       LEAD(QuantitySold) OVER
           (PARTITION BY ProductID ORDER BY SalesMonth) AS NextMonthSales,
       QuantitySold - LAG(QuantitySold) OVER
           (PARTITION BY ProductID ORDER BY SalesMonth) AS ChangeFromPreviousMonth
FROM MonthlyProductSales
ORDER BY ProductID, SalesMonth;
