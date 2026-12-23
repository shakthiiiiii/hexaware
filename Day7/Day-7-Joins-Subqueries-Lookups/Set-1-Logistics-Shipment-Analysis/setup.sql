-- Day7 | Shakthi | Adapted practice assignment
IF DB_ID('LogisticsDB') IS NOT NULL
BEGIN
    ALTER DATABASE LogisticsDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE LogisticsDB;
END
GO

CREATE DATABASE LogisticsDB;
GO

USE LogisticsDB;
GO

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL
);

CREATE TABLE Hubs (
    HubID INT PRIMARY KEY,
    HubName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Region VARCHAR(30) NOT NULL
);

CREATE TABLE Carriers (
    CarrierID INT PRIMARY KEY,
    CarrierName VARCHAR(100) NOT NULL,
    ServiceType VARCHAR(30) NOT NULL,
    CarrierDelayDays INT NOT NULL CHECK (CarrierDelayDays >= 0)
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(100) NOT NULL,
    JobTitle VARCHAR(50) NOT NULL,
    HubID INT NOT NULL,
    SupervisorID INT NULL,
    FOREIGN KEY (HubID) REFERENCES Hubs(HubID),
    FOREIGN KEY (SupervisorID) REFERENCES Employees(EmployeeID)
);

CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    CarrierID INT NOT NULL,
    SourceHubID INT NOT NULL,
    DestHubID INT NOT NULL,
    ShipmentDate DATE NOT NULL,
    DeliveryDate DATE NULL,
    ShippingCost DECIMAL(10, 2) NOT NULL CHECK (ShippingCost > 0),
    DelayDays INT NOT NULL CHECK (DelayDays >= 0),
    Status VARCHAR(30) NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (CarrierID) REFERENCES Carriers(CarrierID),
    FOREIGN KEY (SourceHubID) REFERENCES Hubs(HubID),
    FOREIGN KEY (DestHubID) REFERENCES Hubs(HubID)
);

CREATE TABLE DeliveryEvents (
    EventID INT PRIMARY KEY,
    ShipmentID INT NOT NULL,
    HubID INT NOT NULL,
    EventTime DATETIME NOT NULL,
    EventType VARCHAR(50) NOT NULL,
    Remarks VARCHAR(150) NULL,
    FOREIGN KEY (ShipmentID) REFERENCES Shipments(ShipmentID),
    FOREIGN KEY (HubID) REFERENCES Hubs(HubID)
);
GO

INSERT INTO Customers (CustomerID, CustomerName, City, Email, Phone) VALUES
(101, 'Asha Logistics Pvt Ltd', 'Chennai', 'asha@example.com', '9840100101'),
(102, 'Bharat Retail Co', 'Mumbai', 'bharat@example.com', '9820100102'),
(103, 'Crest Electronics', 'Bengaluru', 'crest@example.com', '9845100103'),
(104, 'Delta Pharma', 'Hyderabad', 'delta@example.com', '9848100104'),
(105, 'Evergreen Foods', 'Delhi', 'evergreen@example.com', '9811100105'),
(106, 'Zenith Textiles', 'Kolkata', 'zenith@example.com', '9830100106');

INSERT INTO Hubs (HubID, HubName, City, Region) VALUES
(1, 'Chennai Central Hub', 'Chennai', 'South'),
(2, 'Mumbai West Hub', 'Mumbai', 'West'),
(3, 'Bengaluru Tech Hub', 'Bengaluru', 'South'),
(4, 'Delhi North Hub', 'Delhi', 'North'),
(5, 'Hyderabad South Hub', 'Hyderabad', 'South');

INSERT INTO Carriers (CarrierID, CarrierName, ServiceType, CarrierDelayDays) VALUES
(1, 'SwiftExpress', 'Express', 1),
(2, 'BlueCargo', 'Standard', 3),
(3, 'FastTrack Freight', 'Priority', 2),
(4, 'MetroHaul', 'Economy', 6);

INSERT INTO Employees (EmployeeID, EmployeeName, JobTitle, HubID, SupervisorID) VALUES
(1, 'Ravi Kumar', 'Operations Director', 1, NULL),
(2, 'Meera Nair', 'Hub Manager', 1, 1),
(3, 'Arjun Verma', 'Hub Manager', 2, 1),
(4, 'Priya Menon', 'Dispatch Coordinator', 1, 2),
(5, 'Karthik Rao', 'Dispatch Coordinator', 2, 3),
(6, 'Sneha Iyer', 'Logistics Analyst', 3, 2);

INSERT INTO Shipments (ShipmentID, CustomerID, CarrierID, SourceHubID, DestHubID, ShipmentDate, DeliveryDate, ShippingCost, DelayDays, Status) VALUES
(1001, 101, 1, 1, 1, '2026-11-01', '2026-11-02', 1200.00, 0, 'Delivered'),
(1002, 101, 1, 1, 2, '2026-11-02', '2026-11-05', 2500.00, 1, 'Delivered'),
(1003, 101, 2, 2, 3, '2026-11-03', '2026-11-09', 2200.00, 3, 'Delayed'),
(1004, 101, 4, 2, 4, '2026-11-04', '2026-11-13', 3100.00, 5, 'Delayed'),
(1005, 101, 2, 3, 5, '2026-11-05', '2026-11-12', 2100.00, 4, 'Delayed'),
(1006, 102, 1, 1, 1, '2026-11-06', '2026-11-08', 1800.00, 1, 'Delivered'),
(1007, 102, 3, 2, 2, '2026-11-07', '2026-11-11', 1900.00, 2, 'Delivered'),
(1008, 102, 3, 3, 3, '2026-11-08', '2026-11-10', 1600.00, 0, 'Delivered'),
(1009, 103, 4, 1, 4, '2026-11-09', '2026-11-17', 2700.00, 4, 'Delayed'),
(1010, 103, 2, 2, 5, '2026-11-10', '2026-11-16', 1400.00, 3, 'Delayed'),
(1011, 104, 1, 3, 1, '2026-11-11', NULL, 950.00, 0, 'Pending'),
(1012, 104, 3, 1, 2, '2026-11-12', NULL, 1500.00, 1, 'Pending');

INSERT INTO DeliveryEvents (EventID, ShipmentID, HubID, EventTime, EventType, Remarks) VALUES
(1, 1001, 1, '2026-11-01 09:00:00', 'Picked Up', 'Package collected from sender'),
(2, 1001, 1, '2026-11-02 14:30:00', 'Delivered', 'Signed by receiver'),
(3, 1002, 1, '2026-11-02 10:00:00', 'Dispatched', 'Left Chennai Central Hub'),
(4, 1002, 2, '2026-11-05 16:00:00', 'Delivered', 'Delivered at Mumbai dock'),
(5, 1003, 2, '2026-11-03 11:00:00', 'Dispatched', 'Left Mumbai West Hub'),
(6, 1003, 3, '2026-11-07 18:00:00', 'Held at Hub', 'Weather delay'),
(7, 1003, 3, '2026-11-09 12:15:00', 'Delivered', 'Delivered after delay'),
(8, 1004, 2, '2026-11-04 08:30:00', 'Picked Up', 'Loaded onto truck'),
(9, 1004, 4, '2026-11-13 17:45:00', 'Delivered', 'Delayed by highway closure'),
(10, 1005, 3, '2026-11-05 10:20:00', 'In Transit', 'En route to Hyderabad'),
(11, 1006, 1, '2026-11-08 13:00:00', 'Delivered', 'Delivered on time'),
(12, 1007, 2, '2026-11-11 15:10:00', 'Delivered', 'Delivered to warehouse'),
(13, 1008, 3, '2026-11-10 11:40:00', 'Delivered', 'Delivered early'),
(14, 1009, 4, '2026-11-17 19:00:00', 'Delivered', 'Delivered late due to traffic'),
(15, 1010, 5, '2026-11-16 14:20:00', 'Delivered', 'Delivered after hub wait');
GO

SELECT 'Customers' AS TableName, COUNT(*) AS TotalRows FROM Customers
UNION ALL SELECT 'Hubs', COUNT(*) FROM Hubs
UNION ALL SELECT 'Carriers', COUNT(*) FROM Carriers
UNION ALL SELECT 'Employees', COUNT(*) FROM Employees
UNION ALL SELECT 'Shipments', COUNT(*) FROM Shipments
UNION ALL SELECT 'DeliveryEvents', COUNT(*) FROM DeliveryEvents;
GO
