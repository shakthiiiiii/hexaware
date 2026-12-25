-- Practice project | Set-1-Bank-Account-Transfer
-- Transaction and reporting exercises

USE BankFundsDB;
GO

-- Monthly statement using a CTE, ROW_NUMBER and LAG.
;WITH MonthlyStatement AS
(
    SELECT
        AccountID,
        TransactionID,
        TransactionDate,
        YEAR(TransactionDate) AS StatementYear,
        MONTH(TransactionDate) AS StatementMonth,
        TransactionType,
        Amount,
        BalanceAfter,
        ROW_NUMBER() OVER
        (
            PARTITION BY AccountID, YEAR(TransactionDate), MONTH(TransactionDate)
            ORDER BY TransactionDate, TransactionID
        ) AS TransactionNumber,
        LAG(BalanceAfter) OVER
        (
            PARTITION BY AccountID
            ORDER BY TransactionDate, TransactionID
        ) AS PreviousBalance
    FROM dbo.BankTransactions
)
SELECT AccountID, StatementYear, StatementMonth, TransactionNumber,
       TransactionDate, TransactionType, Amount, PreviousBalance, BalanceAfter
FROM MonthlyStatement
ORDER BY AccountID, StatementYear, StatementMonth, TransactionNumber;
