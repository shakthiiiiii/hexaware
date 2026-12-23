-- Day7 | Shakthi | Adapted practice assignment
USE BankLoanDB;
GO

SELECT
    l.LoanID,
    c.CustomerName,
    l.LoanType,
    l.LoanAmount,
    l.Status
FROM Loans l
INNER JOIN Customers c
    ON l.CustomerID = c.CustomerID
ORDER BY l.LoanID;
GO

SELECT
    l.LoanID,
    b.BranchName,
    b.City,
    l.LoanType,
    l.LoanAmount
FROM Loans l
INNER JOIN Branches b
    ON l.BranchID = b.BranchID
ORDER BY l.LoanID;
GO

SELECT
    l.LoanID,
    c.CustomerName,
    b.BranchName,
    l.LoanAmount,
    l.OverdueInstalments,
    l.Status
FROM Loans l
INNER JOIN Customers c
    ON l.CustomerID = c.CustomerID
INNER JOIN Branches b
    ON l.BranchID = b.BranchID
WHERE l.OverdueInstalments > 3
ORDER BY l.OverdueInstalments DESC, l.LoanID;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(DISTINCT l.BranchID) AS BranchCount,
    COUNT(l.LoanID) AS TotalLoans
FROM Customers c
INNER JOIN Loans l
    ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(DISTINCT l.BranchID) > 1
ORDER BY c.CustomerID;
GO

SELECT DISTINCT
    g.GuarantorID,
    g.GuarantorName,
    l1.LoanID AS GuaranteedLoanID,
    c1.CustomerName AS GuaranteedBorrower,
    l2.LoanID AS OwnLoanID,
    l2.LoanAmount AS OwnLoanAmount
FROM Loans l1
INNER JOIN Customers c1
    ON l1.CustomerID = c1.CustomerID
INNER JOIN LoanGuarantors lg
    ON l1.LoanID = lg.LoanID
INNER JOIN Guarantors g
    ON lg.GuarantorID = g.GuarantorID
INNER JOIN Loans l2
    ON g.CustomerID = l2.CustomerID
   AND l1.LoanID <> l2.LoanID
ORDER BY g.GuarantorID, l2.LoanID;
GO

SELECT
    b.BranchID,
    b.BranchName,
    b.City,
    b.IFSCCode
FROM Branches b
LEFT JOIN Loans l
    ON b.BranchID = l.BranchID
WHERE l.LoanID IS NULL
ORDER BY b.BranchID;
GO

SELECT
    l.LoanID,
    l.LoanType,
    l.LoanAmount,
    r.RepaymentID,
    r.PaymentDate,
    r.AmountPaid,
    r.PaymentMode
FROM Loans l
LEFT JOIN Repayments r
    ON l.LoanID = r.LoanID
ORDER BY l.LoanID, r.PaymentDate;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(l.LoanID) AS LoanCount,
    SUM(l.LoanAmount) AS TotalLoanAmount
FROM Customers c
INNER JOIN Loans l
    ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID, c.CustomerName
ORDER BY TotalLoanAmount DESC;
GO

SELECT
    l.LoanID,
    c.CustomerName,
    l.LoanType,
    l.LoanAmount,
    l.Status
FROM Loans l
INNER JOIN Customers c
    ON l.CustomerID = c.CustomerID
LEFT JOIN Repayments r
    ON l.LoanID = r.LoanID
WHERE r.RepaymentID IS NULL
ORDER BY l.LoanID;
GO

SELECT
    c.CustomerID,
    c.CustomerName AS BorrowerName,
    l.LoanID,
    l.LoanType,
    l.LoanAmount,
    ISNULL(g.GuarantorName, 'No Guarantor Assigned') AS GuarantorName,
    ISNULL(lg.Relationship, '-') AS Relationship
FROM Customers c
INNER JOIN Loans l
    ON c.CustomerID = l.CustomerID
LEFT JOIN LoanGuarantors lg
    ON l.LoanID = lg.LoanID
LEFT JOIN Guarantors g
    ON lg.GuarantorID = g.GuarantorID
ORDER BY c.CustomerID, l.LoanID;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    b.BranchName,
    (SELECT SUM(l_all.LoanAmount)
     FROM Loans l_all
     WHERE l_all.CustomerID = c.CustomerID) AS TotalCustomerExposure,
    CAST((
        SELECT AVG(CustomerTotal)
        FROM (
            SELECT SUM(l2.LoanAmount) AS CustomerTotal
            FROM Loans l2
            WHERE l2.BranchID = l.BranchID
            GROUP BY l2.CustomerID
        ) AS BranchCustomers
    ) AS DECIMAL(12, 2)) AS BranchAverageExposure
FROM Customers c
INNER JOIN Loans l
    ON c.CustomerID = l.CustomerID
INNER JOIN Branches b
    ON l.BranchID = b.BranchID
GROUP BY c.CustomerID, c.CustomerName, b.BranchID, b.BranchName, l.BranchID
HAVING (SELECT SUM(l_all.LoanAmount)
        FROM Loans l_all
        WHERE l_all.CustomerID = c.CustomerID) > (
    SELECT AVG(CustomerTotal)
    FROM (
        SELECT SUM(l2.LoanAmount) AS CustomerTotal
        FROM Loans l2
        WHERE l2.BranchID = l.BranchID
        GROUP BY l2.CustomerID
    ) AS BranchCustomers
)
ORDER BY b.BranchID, TotalCustomerExposure DESC;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    c.City
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Loans l
    WHERE l.CustomerID = c.CustomerID
)
ORDER BY c.CustomerID;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    c.City
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Loans l
    WHERE l.CustomerID = c.CustomerID
)
AND NOT EXISTS (
    SELECT 1
    FROM Loans l
    INNER JOIN Repayments r
        ON l.LoanID = r.LoanID
    WHERE l.CustomerID = c.CustomerID
      AND r.PaymentDate >= DATEADD(DAY, -60, CAST(GETDATE() AS DATE))
)
ORDER BY c.CustomerID;
GO

SELECT
    l1.LoanID,
    l1.BranchID,
    l1.LoanType,
    l1.LoanAmount
FROM Loans l1
WHERE l1.LoanAmount > (
    SELECT AVG(l2.LoanAmount)
    FROM Loans l2
    WHERE l2.BranchID = l1.BranchID
)
ORDER BY l1.BranchID, l1.LoanAmount DESC;
GO

SELECT
    l.LoanID,
    l.BranchID,
    l.LoanType,
    l.LoanAmount
FROM Loans l
WHERE l.LoanAmount > (
    SELECT AVG(LoanAmount)
    FROM Loans
)
ORDER BY l.LoanAmount DESC;
GO

SELECT
    b.BranchID,
    b.BranchName,
    MAX(l.LoanAmount) AS HighestLoanAmount
FROM Branches b
INNER JOIN Loans l
    ON b.BranchID = l.BranchID
GROUP BY b.BranchID, b.BranchName
HAVING MAX(l.LoanAmount) > (
    SELECT AVG(BranchMax.MaxLoan)
    FROM (
        SELECT BranchID, MAX(LoanAmount) AS MaxLoan
        FROM Loans
        GROUP BY BranchID
    ) AS BranchMax
)
ORDER BY HighestLoanAmount DESC;
GO
