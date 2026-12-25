CREATE DATABASE RetailFulfilmentDB;
GO
USE RetailFulfilmentDB;
GO

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(80) NOT NULL,
    City VARCHAR(50) NOT NULL
);

CREATE TABLE Product (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(80) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL CHECK (CostPrice >= 0),
    SellingPrice DECIMAL(10,2) NOT NULL CHECK (SellingPrice > 0),
    StockQty INT NOT NULL CHECK (StockQty >= 0),
    SupplierName VARCHAR(80) NOT NULL
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    OrderStatus VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (OrderStatus IN ('Pending', 'Processing', 'Shipped', 'Completed', 'Cancelled')),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE OrderLine (
    OrderLineID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

CREATE TABLE OrderFollowUp (
    FollowUpID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    FollowUpDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    Note VARCHAR(200) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

INSERT INTO Customer VALUES
(1, 'Kavin', 'Salem'), (2, 'Nila', 'Coimbatore'), (3, 'Vijay', 'Chennai');

INSERT INTO Product VALUES
(101, 'Keyboard', 450, 650, 20, 'Metro Supplies'),
(102, 'Mouse', 150, 250, 8, 'Nova Traders'),
(103, 'Monitor', 5200, 6500, 3, 'Pixel Store');

INSERT INTO Orders (CustomerID, OrderDate, OrderStatus) VALUES
(1, DATEADD(DAY,-5,CAST(GETDATE() AS DATE)), 'Pending'),
(2, DATEADD(DAY,-1,CAST(GETDATE() AS DATE)), 'Pending'),
(3, CAST(GETDATE() AS DATE), 'Completed');

INSERT INTO OrderLine (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 101, 1, 650), (2, 102, 2, 250), (3, 103, 1, 6500);
GO
