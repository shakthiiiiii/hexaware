-- Practice project | Set-1-Bank-Account-Transfer
-- Transaction and reporting exercises

-- Set 1: Bank Funds Transfer
IF DB_ID('BankFundsDB') IS NULL
    CREATE DATABASE BankFundsDB;
GO
USE BankFundsDB;
GO

DROP TABLE IF EXISTS dbo.BankTransactions;
DROP TABLE IF EXISTS dbo.Accounts;
GO

CREATE TABLE dbo.Accounts
(
    AccountID INT PRIMARY KEY,
    AccountName VARCHAR(50) NOT NULL,
    Balance DECIMAL(12,2) NOT NULL CHECK (Balance >= 0),
    AccountStatus VARCHAR(10) NOT NULL CHECK (AccountStatus IN ('ACTIVE', 'BLOCKED'))
);

CREATE TABLE dbo.BankTransactions
(
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    TransactionType VARCHAR(20) NOT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    BalanceAfter DECIMAL(12,2) NOT NULL CHECK (BalanceAfter >= 0),
    Description VARCHAR(100),
    FOREIGN KEY (AccountID) REFERENCES dbo.Accounts(AccountID)
);
GO

INSERT INTO dbo.Accounts VALUES
(101, 'Anu', 10000.00, 'ACTIVE'),
(102, 'Bala', 5000.00, 'ACTIVE'),
(103, 'Blocked Account', 3000.00, 'BLOCKED');

INSERT INTO dbo.BankTransactions
    (AccountID, TransactionDate, TransactionType, Amount, BalanceAfter, Description)
VALUES
(101, '2026-01-05T09:00:00', 'CREDIT', 12000.00, 12000.00, 'Opening deposit'),
(101, '2026-01-10T10:00:00', 'DEBIT', 2000.00, 10000.00, 'ATM withdrawal'),
(101, '2026-02-03T11:00:00', 'CREDIT', 1500.00, 11500.00, 'Salary adjustment'),
(101, '2026-02-12T12:00:00', 'DEBIT', 1500.00, 10000.00, 'Bill payment'),
(102, '2026-01-02T09:00:00', 'CREDIT', 5000.00, 5000.00, 'Opening deposit');

-- Task 1: Successful transfer with validation and transaction handling.
DECLARE @senderIDValue INT = 101, @receiverIDValue INT = 102, @amountValue DECIMAL(12,2) = 1000.00;
BEGIN TRY
    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountID = @senderIDValue)
        THROW 50001, 'Sender account does not exist.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE AccountID = @receiverIDValue)
        THROW 50002, 'Receiver account does not exist.', 1;

    IF (SELECT AccountStatus FROM dbo.Accounts WHERE AccountID = @senderIDValue) <> 'ACTIVE'
        THROW 50003, 'Sender account is not active.', 1;

    IF (SELECT AccountStatus FROM dbo.Accounts WHERE AccountID = @receiverIDValue) <> 'ACTIVE'
        THROW 50004, 'Receiver account is not active.', 1;

    IF (SELECT Balance FROM dbo.Accounts WHERE AccountID = @senderIDValue) < @amountValue
        THROW 50005, 'Insufficient balance.', 1;

    UPDATE dbo.Accounts SET Balance = Balance - @amountValue WHERE AccountID = @senderIDValue;
    INSERT INTO dbo.BankTransactions(AccountID, TransactionType, Amount, BalanceAfter, Description)
    SELECT AccountID, 'DEBIT', @amountValue, Balance, 'Transfer to account 102'
    FROM dbo.Accounts WHERE AccountID = @senderIDValue;

    UPDATE dbo.Accounts SET Balance = Balance + @amountValue WHERE AccountID = @receiverIDValue;
    INSERT INTO dbo.BankTransactions(AccountID, TransactionType, Amount, BalanceAfter, Description)
    SELECT AccountID, 'CREDIT', @amountValue, Balance, 'Transfer from account 101'
    FROM dbo.Accounts WHERE AccountID = @receiverIDValue;

    COMMIT TRANSACTION;
    PRINT 'Transfer completed successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('Transfer failed: ', ERROR_MESSAGE());
    THROW;
END CATCH;
GO

-- Task 2: Deliberate failure after debit. Both balances must return to their starting values.
SELECT AccountID, Balance AS BalanceBeforeFailure
INTO #BeforeFailure
FROM dbo.Accounts WHERE AccountID IN (101, 102);

BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Accounts SET Balance = Balance - 500.00 WHERE AccountID = 101;
    THROW 50010, 'Deliberate test failure after debit.', 1;
    UPDATE dbo.Accounts SET Balance = Balance + 500.00 WHERE AccountID = 102;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('Expected failure caught: ', ERROR_MESSAGE());
END CATCH;

SELECT A.AccountID, B.BalanceBeforeFailure, A.Balance AS BalanceAfterRollback,
       CASE WHEN A.Balance = B.BalanceBeforeFailure THEN 'ROLLBACK VERIFIED'
            ELSE 'CHECK REQUIRED' END AS RollbackResult
FROM dbo.Accounts A
JOIN #BeforeFailure B ON A.AccountID = B.AccountID;
DROP TABLE #BeforeFailure;
GO

-- Task 3: Savepoint removes only the fee entry; the transfer remains committed.
DECLARE @feeSenderValue INT = 101, @feeReceiverValue INT = 102;
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Accounts SET Balance = Balance - 200.00 WHERE AccountID = @feeSenderValue;
    UPDATE dbo.Accounts SET Balance = Balance + 200.00 WHERE AccountID = @feeReceiverValue;

    SAVE TRANSACTION FeeSavepoint;

    -- Simulate a fee-posting step that must be cancelled.
    UPDATE dbo.Accounts SET Balance = Balance - 25.00 WHERE AccountID = @feeSenderValue;
    PRINT 'Fee was temporarily posted. Rolling back only the fee step.';

    ROLLBACK TRANSACTION FeeSavepoint;

    COMMIT TRANSACTION;
    PRINT 'Transfer committed; fee step rolled back.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('Savepoint example failed: ', ERROR_MESSAGE());
    THROW;
END CATCH;
GO

SELECT AccountID, AccountName, Balance, AccountStatus
FROM dbo.Accounts ORDER BY AccountID;

SELECT * FROM dbo.BankTransactions ORDER BY TransactionDate, TransactionID;
