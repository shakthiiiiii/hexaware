-- Day7 | Shakthi | Adapted practice assignment
IF DB_ID('BankLoanDB') IS NOT NULL
BEGIN
    ALTER DATABASE BankLoanDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BankLoanDB;
END
GO

CREATE DATABASE BankLoanDB;
GO

USE BankLoanDB;
GO

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Branches (
    BranchID INT PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    IFSCCode VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE Loans (
    LoanID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    BranchID INT NOT NULL,
    LoanType VARCHAR(40) NOT NULL,
    LoanAmount DECIMAL(12, 2) NOT NULL CHECK (LoanAmount > 0),
    InterestRate DECIMAL(4, 2) NOT NULL CHECK (InterestRate > 0),
    StartDate DATE NOT NULL,
    Status VARCHAR(20) NOT NULL,
    OverdueInstalments INT NOT NULL DEFAULT 0 CHECK (OverdueInstalments >= 0),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (BranchID) REFERENCES Branches(BranchID)
);

CREATE TABLE Repayments (
    RepaymentID INT PRIMARY KEY,
    LoanID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    AmountPaid DECIMAL(12, 2) NOT NULL CHECK (AmountPaid > 0),
    PaymentMode VARCHAR(20) NOT NULL,
    FOREIGN KEY (LoanID) REFERENCES Loans(LoanID)
);

CREATE TABLE Guarantors (
    GuarantorID INT PRIMARY KEY,
    GuarantorName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    CustomerID INT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE LoanGuarantors (
    LoanID INT NOT NULL,
    GuarantorID INT NOT NULL,
    Relationship VARCHAR(30) NOT NULL,
    PRIMARY KEY (LoanID, GuarantorID),
    FOREIGN KEY (LoanID) REFERENCES Loans(LoanID),
    FOREIGN KEY (GuarantorID) REFERENCES Guarantors(GuarantorID)
);
GO

INSERT INTO Customers (CustomerID, CustomerName, City, Phone, Email) VALUES
(201, 'Rajesh Sharma', 'Mumbai', '9820200201', 'rajesh@example.com'),
(202, 'Anita Desai', 'Pune', '9822200202', 'anita@example.com'),
(203, 'Vikram Patel', 'Ahmedabad', '9825200203', 'vikram@example.com'),
(204, 'Kavita Rao', 'Bengaluru', '9845200204', 'kavita@example.com'),
(205, 'Suresh Nair', 'Chennai', '9840200205', 'suresh@example.com'),
(206, 'Pooja Mehta', 'Mumbai', '9820200206', 'pooja@example.com'),
(207, 'Manoj Verma', 'Delhi', '9811200207', 'manoj@example.com');

INSERT INTO Branches (BranchID, BranchName, City, IFSCCode) VALUES
(1, 'Mumbai Main Branch', 'Mumbai', 'BANK0001001'),
(2, 'Pune Central Branch', 'Pune', 'BANK0001002'),
(3, 'Bengaluru Tech Branch', 'Bengaluru', 'BANK0001003'),
(4, 'Chennai South Branch', 'Chennai', 'BANK0001004'),
(5, 'Jaipur City Branch', 'Jaipur', 'BANK0001005');

INSERT INTO Loans (LoanID, CustomerID, BranchID, LoanType, LoanAmount, InterestRate, StartDate, Status, OverdueInstalments) VALUES
(5001, 201, 1, 'Home Loan', 2500000.00, 8.50, DATEADD(DAY, -360, CAST(GETDATE() AS DATE)), 'Active', 0),
(5002, 201, 2, 'Auto Loan', 800000.00, 9.20, DATEADD(DAY, -240, CAST(GETDATE() AS DATE)), 'Active', 1),
(5003, 202, 1, 'Business Loan', 1500000.00, 10.50, DATEADD(DAY, -300, CAST(GETDATE() AS DATE)), 'Overdue', 4),
(5004, 202, 3, 'Personal Loan', 300000.00, 12.00, DATEADD(DAY, -200, CAST(GETDATE() AS DATE)), 'Active', 0),
(5005, 203, 1, 'Personal Loan', 400000.00, 11.50, DATEADD(DAY, -270, CAST(GETDATE() AS DATE)), 'Overdue', 5),
(5006, 204, 2, 'Home Loan', 3200000.00, 8.40, DATEADD(DAY, -400, CAST(GETDATE() AS DATE)), 'Active', 0),
(5007, 205, 3, 'Education Loan', 600000.00, 9.00, DATEADD(DAY, -90, CAST(GETDATE() AS DATE)), 'Pending', 0),
(5008, 206, 2, 'Business Loan', 1200000.00, 10.75, DATEADD(DAY, -320, CAST(GETDATE() AS DATE)), 'Overdue', 4),
(5009, 207, 1, 'Auto Loan', 900000.00, 9.50, DATEADD(DAY, -180, CAST(GETDATE() AS DATE)), 'Closed', 0);

INSERT INTO Repayments (RepaymentID, LoanID, PaymentDate, AmountPaid, PaymentMode) VALUES
(1, 5001, DATEADD(DAY, -75, CAST(GETDATE() AS DATE)), 25000.00, 'ECS'),
(2, 5001, DATEADD(DAY, -45, CAST(GETDATE() AS DATE)), 25000.00, 'ECS'),
(3, 5001, DATEADD(DAY, -15, CAST(GETDATE() AS DATE)), 25000.00, 'UPI'),
(4, 5002, DATEADD(DAY, -20, CAST(GETDATE() AS DATE)), 18000.00, 'NEFT'),
(5, 5003, DATEADD(DAY, -120, CAST(GETDATE() AS DATE)), 30000.00, 'ECS'),
(6, 5003, DATEADD(DAY, -90, CAST(GETDATE() AS DATE)), 30000.00, 'ECS'),
(7, 5004, DATEADD(DAY, -80, CAST(GETDATE() AS DATE)), 12000.00, 'UPI'),
(8, 5005, DATEADD(DAY, -95, CAST(GETDATE() AS DATE)), 15000.00, 'Cash'),
(9, 5006, DATEADD(DAY, -50, CAST(GETDATE() AS DATE)), 32000.00, 'ECS'),
(10, 5006, DATEADD(DAY, -10, CAST(GETDATE() AS DATE)), 32000.00, 'ECS'),
(11, 5008, DATEADD(DAY, -110, CAST(GETDATE() AS DATE)), 28000.00, 'NEFT'),
(12, 5009, DATEADD(DAY, -30, CAST(GETDATE() AS DATE)), 45000.00, 'NEFT'),
(13, 5009, DATEADD(DAY, -5, CAST(GETDATE() AS DATE)), 45000.00, 'UPI');

INSERT INTO Guarantors (GuarantorID, GuarantorName, Phone, CustomerID) VALUES
(301, 'Vikram Patel', '9825200203', 203),
(302, 'Kavita Rao', '9845200204', 204),
(303, 'Ramesh Iyer', '9840999303', NULL),
(304, 'Sunita Joshi', '9822999304', NULL),
(305, 'Rajesh Sharma', '9820200201', 201);

INSERT INTO LoanGuarantors (LoanID, GuarantorID, Relationship) VALUES
(5001, 301, 'Business Partner'),
(5003, 302, 'Colleague'),
(5005, 303, 'Father'),
(5006, 305, 'Friend'),
(5007, 304, 'Aunt');
GO

SELECT 'Customers' AS TableName, COUNT(*) AS TotalRows FROM Customers
UNION ALL SELECT 'Branches', COUNT(*) FROM Branches
UNION ALL SELECT 'Loans', COUNT(*) FROM Loans
UNION ALL SELECT 'Repayments', COUNT(*) FROM Repayments
UNION ALL SELECT 'Guarantors', COUNT(*) FROM Guarantors
UNION ALL SELECT 'LoanGuarantors', COUNT(*) FROM LoanGuarantors;
GO
