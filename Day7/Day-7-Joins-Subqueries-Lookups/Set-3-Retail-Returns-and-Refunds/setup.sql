-- Day7 | Shakthi | Adapted practice assignment
IF DB_ID('RetailReturnsDB') IS NOT NULL
BEGIN
    ALTER DATABASE RetailReturnsDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RetailReturnsDB;
END
GO

CREATE DATABASE RetailReturnsDB;
GO

USE RetailReturnsDB;
GO

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(40) NOT NULL,
    UnitPrice DECIMAL(10, 2) NOT NULL CHECK (UnitPrice > 0)
);

CREATE TABLE Stores (
    StoreID INT PRIMARY KEY,
    StoreName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Region VARCHAR(30) NOT NULL
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(100) NOT NULL,
    JobTitle VARCHAR(50) NOT NULL,
    StoreID INT NOT NULL,
    ManagerID INT NULL,
    FOREIGN KEY (StoreID) REFERENCES Stores(StoreID),
    FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID)
);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    StoreID INT NOT NULL,
    SaleDate DATE NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    TotalAmount DECIMAL(12, 2) NOT NULL CHECK (TotalAmount > 0),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (StoreID) REFERENCES Stores(StoreID)
);

CREATE TABLE Returns (
    ReturnID INT PRIMARY KEY,
    SaleID INT NOT NULL,
    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    StoreID INT NOT NULL,
    ReturnDate DATE NOT NULL,
    ReturnQty INT NOT NULL CHECK (ReturnQty > 0),
    Reason VARCHAR(100) NOT NULL,
    FOREIGN KEY (SaleID) REFERENCES Sales(SaleID),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (StoreID) REFERENCES Stores(StoreID)
);

CREATE TABLE Refunds (
    RefundID INT PRIMARY KEY,
    ReturnID INT NOT NULL UNIQUE,
    RefundDate DATE NOT NULL,
    RefundAmount DECIMAL(12, 2) NOT NULL CHECK (RefundAmount > 0),
    RefundMethod VARCHAR(30) NOT NULL,
    RefundStatus VARCHAR(20) NOT NULL,
    FOREIGN KEY (ReturnID) REFERENCES Returns(ReturnID)
);

CREATE TABLE ReturnFeedback (
    FeedbackID INT PRIMARY KEY,
    ReturnID INT NOT NULL,
    SubmittedByCustomerID INT NULL,
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comments VARCHAR(200) NOT NULL,
    FeedbackDate DATE NOT NULL,
    FOREIGN KEY (ReturnID) REFERENCES Returns(ReturnID),
    FOREIGN KEY (SubmittedByCustomerID) REFERENCES Customers(CustomerID)
);
GO

INSERT INTO Customers (CustomerID, CustomerName, City, Email) VALUES
(301, 'Neha Kapoor', 'Delhi', 'neha@example.com'),
(302, 'Amit Joshi', 'Mumbai', 'amit@example.com'),
(303, 'Divya Reddy', 'Hyderabad', 'divya@example.com'),
(304, 'Rohan Nair', 'Bengaluru', 'rohan@example.com'),
(305, 'Sanya Gupta', 'Delhi', 'sanya@example.com'),
(306, 'Arjun Malhotra', 'Mumbai', 'arjun@example.com'),
(307, 'Kiran Verma', 'Chennai', 'kiran@example.com');

INSERT INTO Products (ProductID, ProductName, Category, UnitPrice) VALUES
(1, 'Wireless Headphones', 'Electronics', 2500.00),
(2, 'Smart Watch', 'Electronics', 4500.00),
(3, 'Cotton Shirt', 'Apparel', 1200.00),
(4, 'Running Shoes', 'Footwear', 3200.00),
(5, 'Backpack', 'Accessories', 1500.00),
(6, 'Water Bottle', 'Accessories', 600.00);

INSERT INTO Stores (StoreID, StoreName, City, Region) VALUES
(1, 'Delhi Connaught Store', 'Delhi', 'North'),
(2, 'Noida Mall Store', 'Noida', 'North'),
(3, 'Jaipur Plaza Store', 'Jaipur', 'North'),
(4, 'Mumbai Bandra Store', 'Mumbai', 'West'),
(5, 'Pune West Store', 'Pune', 'West');

INSERT INTO Employees (EmployeeID, EmployeeName, JobTitle, StoreID, ManagerID) VALUES
(1, 'Vikram Sethi', 'Regional Manager', 1, NULL),
(2, 'Anjali Rao', 'Store Manager', 1, 1),
(3, 'Deepak Nair', 'Store Manager', 4, 1),
(4, 'Rekha Sharma', 'Returns Associate', 1, 2),
(5, 'Mohit Das', 'Returns Associate', 4, 3),
(6, 'Tina Paul', 'Customer Service', 2, 2);

INSERT INTO Sales (SaleID, CustomerID, ProductID, StoreID, SaleDate, Quantity, TotalAmount) VALUES
(1, 301, 1, 1, '2026-10-01', 10, 25000.00),
(2, 302, 1, 4, '2026-10-03', 10, 25000.00),
(3, 303, 2, 2, '2026-10-05', 5, 22500.00),
(4, 305, 2, 1, '2026-10-07', 5, 22500.00),
(5, 304, 3, 3, '2026-10-08', 25, 30000.00),
(6, 306, 3, 4, '2026-10-10', 15, 18000.00),
(7, 302, 4, 4, '2026-10-12', 10, 32000.00),
(8, 301, 5, 5, '2026-10-14', 25, 37500.00),
(9, 307, 6, 3, '2026-10-15', 18, 10800.00),
(10, 301, 2, 1, '2026-10-16', 5, 22500.00);

INSERT INTO Returns (ReturnID, SaleID, CustomerID, ProductID, StoreID, ReturnDate, ReturnQty, Reason) VALUES
(1, 1, 301, 1, 1, '2026-10-18', 2, 'Defective audio'),
(2, 2, 302, 1, 4, '2026-10-19', 2, 'Wrong color'),
(3, 3, 303, 2, 2, '2026-10-20', 1, 'Battery issue'),
(4, 4, 305, 2, 1, '2026-10-21', 1, 'Screen scratch'),
(5, 10, 301, 2, 1, '2026-10-22', 1, 'Changed mind'),
(6, 5, 304, 3, 3, '2026-10-23', 2, 'Size mismatch'),
(7, 6, 306, 3, 4, '2026-10-24', 1, 'Fabric issue'),
(8, 7, 302, 4, 4, '2026-10-25', 2, 'Too tight'),
(9, 8, 301, 5, 5, '2026-10-26', 1, 'Zipper defect');

INSERT INTO Refunds (RefundID, ReturnID, RefundDate, RefundAmount, RefundMethod, RefundStatus) VALUES
(1, 1, '2026-10-20', 5000.00, 'Card', 'Completed'),
(2, 2, '2026-10-21', 5000.00, 'UPI', 'Completed'),
(3, 3, '2026-10-22', 4500.00, 'Card', 'Completed'),
(4, 5, '2026-10-24', 4500.00, 'Wallet', 'Completed'),
(5, 6, '2026-10-25', 2400.00, 'UPI', 'Completed'),
(6, 8, '2026-10-27', 6400.00, 'Bank Transfer', 'Completed'),
(7, 9, '2026-10-28', 1500.00, 'Card', 'Completed');

INSERT INTO ReturnFeedback (FeedbackID, ReturnID, SubmittedByCustomerID, Rating, Comments, FeedbackDate) VALUES
(1, 1, 301, 4, 'Refund was fast and smooth.', '2026-10-22'),
(2, 2, 302, 5, 'Easy return process at store.', '2026-10-23'),
(3, 3, 303, 3, 'Took a few days to inspect.', '2026-10-24'),
(4, 4, NULL, 2, 'Anonymous feedback: waiting for refund.', '2026-10-25'),
(5, 6, 304, 4, 'Helpful store staff.', '2026-10-27');
GO

SELECT 'Customers' AS TableName, COUNT(*) AS TotalRows FROM Customers
UNION ALL SELECT 'Products', COUNT(*) FROM Products
UNION ALL SELECT 'Stores', COUNT(*) FROM Stores
UNION ALL SELECT 'Employees', COUNT(*) FROM Employees
UNION ALL SELECT 'Sales', COUNT(*) FROM Sales
UNION ALL SELECT 'Returns', COUNT(*) FROM Returns
UNION ALL SELECT 'Refunds', COUNT(*) FROM Refunds
UNION ALL SELECT 'ReturnFeedback', COUNT(*) FROM ReturnFeedback;
GO
