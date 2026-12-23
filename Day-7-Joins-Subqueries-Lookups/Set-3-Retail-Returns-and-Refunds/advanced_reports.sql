-- Day7 | Shakthi | Adapted practice assignment
USE RetailReturnsDB;
GO

SELECT
    rt.ReturnID,
    c.CustomerName,
    rt.ReturnDate,
    rt.ReturnQty,
    rt.Reason
FROM Returns rt
INNER JOIN Customers c
    ON rt.CustomerID = c.CustomerID
ORDER BY rt.ReturnID;
GO

SELECT
    rt.ReturnID,
    p.ProductName,
    p.Category,
    rt.ReturnQty,
    rt.Reason
FROM Returns rt
INNER JOIN Products p
    ON rt.ProductID = p.ProductID
ORDER BY rt.ReturnID;
GO

SELECT
    p.ProductID,
    p.ProductName,
    s.TotalSoldQty,
    ISNULL(r.TotalReturnedQty, 0) AS TotalReturnedQty,
    CAST((ISNULL(r.TotalReturnedQty, 0) * 100.0) / s.TotalSoldQty AS DECIMAL(5, 2)) AS ReturnRatePercent
FROM Products p
INNER JOIN (
    SELECT ProductID, SUM(Quantity) AS TotalSoldQty
    FROM Sales
    GROUP BY ProductID
) s
    ON p.ProductID = s.ProductID
LEFT JOIN (
    SELECT ProductID, SUM(ReturnQty) AS TotalReturnedQty
    FROM Returns
    GROUP BY ProductID
) r
    ON p.ProductID = r.ProductID
WHERE (ISNULL(r.TotalReturnedQty, 0) * 100.0) / s.TotalSoldQty > 10
ORDER BY ReturnRatePercent DESC;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    rt.ReturnID,
    rt.ReturnDate,
    rt.Reason
FROM Customers c
INNER JOIN Returns rt
    ON c.CustomerID = rt.CustomerID
LEFT JOIN Refunds rf
    ON rt.ReturnID = rf.ReturnID
WHERE rf.RefundID IS NULL
ORDER BY c.CustomerID;
GO

SELECT
    st.StoreID,
    st.StoreName,
    st.Region,
    SUM(rf.RefundAmount) AS TotalRefundValue
FROM Stores st
INNER JOIN Returns rt
    ON st.StoreID = rt.StoreID
INNER JOIN Refunds rf
    ON rt.ReturnID = rf.ReturnID
GROUP BY st.StoreID, st.StoreName, st.Region
HAVING SUM(rf.RefundAmount) = (
    SELECT MAX(StoreTotals.TotalRefund)
    FROM (
        SELECT rt2.StoreID, SUM(rf2.RefundAmount) AS TotalRefund
        FROM Returns rt2
        INNER JOIN Refunds rf2
            ON rt2.ReturnID = rf2.ReturnID
        GROUP BY rt2.StoreID
    ) AS StoreTotals
);
GO

SELECT
    e.EmployeeID,
    e.EmployeeName AS Employee,
    e.JobTitle,
    ISNULL(m.EmployeeName, 'No Manager (Top Level)') AS Manager
FROM Employees e
LEFT JOIN Employees m
    ON e.ManagerID = m.EmployeeID
ORDER BY e.EmployeeID;
GO

SELECT
    rt.ReturnID,
    rt.ReturnDate,
    rt.Reason,
    rf.RefundID,
    rf.RefundAmount,
    rf.RefundMethod,
    ISNULL(rf.RefundStatus, 'No Refund Yet') AS RefundStatus
FROM Returns rt
LEFT JOIN Refunds rf
    ON rt.ReturnID = rf.ReturnID
ORDER BY rt.ReturnID;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    rt.ReturnID,
    rt.ReturnDate,
    rt.ReturnQty,
    rt.Reason
FROM Customers c
LEFT JOIN Returns rt
    ON c.CustomerID = rt.CustomerID
ORDER BY c.CustomerID, rt.ReturnID;
GO

SELECT
    p.ProductID,
    p.ProductName,
    p.Category,
    p.UnitPrice
FROM Products p
LEFT JOIN Returns rt
    ON p.ProductID = rt.ProductID
WHERE rt.ReturnID IS NULL
ORDER BY p.ProductID;
GO

SELECT
    st.StoreID,
    st.StoreName,
    st.City,
    st.Region,
    ISNULL(SUM(rf.RefundAmount), 0) AS TotalRefundValue
FROM Stores st
LEFT JOIN Returns rt
    ON st.StoreID = rt.StoreID
LEFT JOIN Refunds rf
    ON rt.ReturnID = rf.ReturnID
GROUP BY st.StoreID, st.StoreName, st.City, st.Region
ORDER BY TotalRefundValue DESC;
GO

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE c.CustomerID IN (
    SELECT rf.SubmittedByCustomerID
    FROM ReturnFeedback rf
    WHERE rf.SubmittedByCustomerID IS NOT NULL
)
ORDER BY c.CustomerID;
GO

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE c.CustomerID NOT IN (
    SELECT rf.SubmittedByCustomerID
    FROM ReturnFeedback rf
    WHERE rf.SubmittedByCustomerID IS NOT NULL
)
ORDER BY c.CustomerID;
GO

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE c.CustomerID NOT IN (
    SELECT rf.SubmittedByCustomerID
    FROM ReturnFeedback rf
)
ORDER BY c.CustomerID;
GO

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM ReturnFeedback rf
    WHERE rf.SubmittedByCustomerID = c.CustomerID
)
ORDER BY c.CustomerID;
GO

SELECT
    st.StoreID,
    st.StoreName,
    st.Region,
    SUM(rf.RefundAmount) AS TotalRefund
FROM Stores st
INNER JOIN Returns rt
    ON st.StoreID = rt.StoreID
INNER JOIN Refunds rf
    ON rt.ReturnID = rf.ReturnID
GROUP BY st.StoreID, st.StoreName, st.Region
HAVING SUM(rf.RefundAmount) > ANY (
    SELECT SUM(rf2.RefundAmount)
    FROM Stores st2
    INNER JOIN Returns rt2
        ON st2.StoreID = rt2.StoreID
    INNER JOIN Refunds rf2
        ON rt2.ReturnID = rf2.ReturnID
    WHERE st2.Region = st.Region
      AND st2.StoreID <> st.StoreID
    GROUP BY st2.StoreID
)
ORDER BY st.Region, TotalRefund DESC;
GO

SELECT
    st.StoreID,
    st.StoreName,
    st.Region,
    SUM(rf.RefundAmount) AS TotalRefund
FROM Stores st
INNER JOIN Returns rt
    ON st.StoreID = rt.StoreID
INNER JOIN Refunds rf
    ON rt.ReturnID = rf.ReturnID
GROUP BY st.StoreID, st.StoreName, st.Region
HAVING SUM(rf.RefundAmount) > ALL (
    SELECT SUM(rf2.RefundAmount)
    FROM Stores st2
    INNER JOIN Returns rt2
        ON st2.StoreID = rt2.StoreID
    INNER JOIN Refunds rf2
        ON rt2.ReturnID = rf2.ReturnID
    WHERE st2.Region = st.Region
      AND st2.StoreID <> st.StoreID
    GROUP BY st2.StoreID
)
ORDER BY st.Region, TotalRefund DESC;
GO

SELECT
    p.ProductID,
    p.ProductName,
    SUM(rf.RefundAmount) AS ProductTotalRefund
FROM Products p
INNER JOIN Returns rt
    ON p.ProductID = rt.ProductID
INNER JOIN Refunds rf
    ON rt.ReturnID = rf.ReturnID
GROUP BY p.ProductID, p.ProductName
HAVING SUM(rf.RefundAmount) > (
    SELECT AVG(ProdRefund.TotalRefund)
    FROM (
        SELECT rt2.ProductID, SUM(rf2.RefundAmount) AS TotalRefund
        FROM Returns rt2
        INNER JOIN Refunds rf2
            ON rt2.ReturnID = rf2.ReturnID
        GROUP BY rt2.ProductID
    ) AS ProdRefund
)
ORDER BY ProductTotalRefund DESC;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    SUM(rf.RefundAmount) AS CustomerTotalRefund
FROM Customers c
INNER JOIN Returns rt
    ON c.CustomerID = rt.CustomerID
INNER JOIN Refunds rf
    ON rt.ReturnID = rf.ReturnID
GROUP BY c.CustomerID, c.CustomerName
HAVING SUM(rf.RefundAmount) > (
    SELECT AVG(rf2.RefundAmount)
    FROM Refunds rf2
    WHERE rf2.ReturnID IN (
        SELECT rt2.ReturnID
        FROM Returns rt2
        INNER JOIN Stores st2
            ON rt2.StoreID = st2.StoreID
        WHERE st2.Region = 'North'
    )
)
ORDER BY CustomerTotalRefund DESC;
GO
