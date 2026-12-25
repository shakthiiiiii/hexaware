CREATE DATABASE InsuranceDB;
GO
USE InsuranceDB;
GO

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(80) NOT NULL,
    Phone VARCHAR(20),
    Email VARCHAR(100)
);

CREATE TABLE Policy (
    PolicyID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    AgentID INT NOT NULL,
    DueDate DATE NOT NULL,
    Premium DECIMAL(10,2) NOT NULL CHECK (Premium >= 0),
    PolicyStatus VARCHAR(20) NOT NULL CHECK (PolicyStatus IN ('Active','Lapsed','Cancelled')),
    RiskLevel VARCHAR(20) NOT NULL CHECK (RiskLevel IN ('Low','Medium','High')),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Claim (
    ClaimID INT PRIMARY KEY,
    PolicyID INT NOT NULL,
    ClaimStatus VARCHAR(20) NOT NULL CHECK (ClaimStatus IN ('Pending','Approved','Rejected','Closed')),
    FOREIGN KEY (PolicyID) REFERENCES Policy(PolicyID)
);

CREATE TABLE PolicyAudit (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT NOT NULL,
    ActionName VARCHAR(50) NOT NULL,
    ActionDate DATETIME NOT NULL DEFAULT GETDATE(),
    Details VARCHAR(200)
);

CREATE TABLE PolicyStatusLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    PolicyID INT NOT NULL,
    OldStatus VARCHAR(20) NOT NULL,
    NewStatus VARCHAR(20) NOT NULL,
    LogDate DATETIME NOT NULL DEFAULT GETDATE()
);

INSERT INTO Customer VALUES
(1, 'Meera', '9000000001', 'anitha@mail.com'),
(2, 'Arjun', '9000000002', 'bala@mail.com'),
(3, 'Divakar', '9000000003', 'charan@mail.com');

INSERT INTO Policy VALUES
(201, 1, 501, DATEADD(DAY, 15, CAST(GETDATE() AS DATE)), 12000, 'Active', 'Low'),
(202, 2, 501, DATEADD(DAY, 20, CAST(GETDATE() AS DATE)), 18000, 'Active', 'High'),
(203, 3, 502, DATEADD(DAY, -10, CAST(GETDATE() AS DATE)), 9000, 'Active', 'Medium'),
(204, 1, 502, DATEADD(DAY, -45, CAST(GETDATE() AS DATE)), 7000, 'Active', 'Low');

INSERT INTO Claim VALUES
(301, 202, 'Pending'),
(302, 203, 'Closed');
GO
