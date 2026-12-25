CREATE DATABASE TelecomDB;
GO
USE TelecomDB;
GO

CREATE TABLE Plan (
    PlanID INT PRIMARY KEY,
    PlanName VARCHAR(60) NOT NULL,
    RechargeAmount DECIMAL(10,2) NOT NULL CHECK (RechargeAmount > 0),
    ValidityDays INT NOT NULL CHECK (ValidityDays > 0)
);

CREATE TABLE Subscriber (
    SubscriberID INT PRIMARY KEY,
    SubscriberName VARCHAR(80) NOT NULL,
    SubscriberType VARCHAR(20) NOT NULL CHECK (SubscriberType IN ('Prepaid','Postpaid')),
    Arjunnce DECIMAL(10,2) NOT NULL CHECK (Arjunnce >= 0),
    PlanID INT NOT NULL,
    ValidUntil DATE NOT NULL,
    FOREIGN KEY (PlanID) REFERENCES Plan(PlanID)
);

CREATE TABLE RechargeHistory (
    RechargeID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriberID INT NOT NULL,
    PlanID INT NOT NULL,
    RechargeAmount DECIMAL(10,2) NOT NULL CHECK (RechargeAmount > 0),
    RechargeDate DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (SubscriberID) REFERENCES Subscriber(SubscriberID),
    FOREIGN KEY (PlanID) REFERENCES Plan(PlanID)
);

CREATE TABLE NotificationLog (
    NotificationID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriberID INT NOT NULL,
    MessageText VARCHAR(200) NOT NULL,
    IsRead BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (SubscriberID) REFERENCES Subscriber(SubscriberID)
);

INSERT INTO Plan VALUES
(1, 'Basic 28 Days', 199, 28),
(2, 'Monthly Plus', 299, 30),
(3, 'Long Validity', 499, 84);

INSERT INTO Subscriber VALUES
(1, 'Karthik', 'Prepaid', 35, 1, DATEADD(DAY, 10, CAST(GETDATE() AS DATE))),
(2, 'Pooja', 'Prepaid', 120, 2, DATEADD(DAY, 20, CAST(GETDATE() AS DATE))),
(3, 'Sanjay', 'Postpaid', 20, 3, DATEADD(DAY, 15, CAST(GETDATE() AS DATE))),
(4, 'Keerthi', 'Prepaid', 45, 1, DATEADD(DAY, 3, CAST(GETDATE() AS DATE)));

INSERT INTO RechargeHistory (SubscriberID, PlanID, RechargeAmount, RechargeDate) VALUES
(1, 1, 199, DATEADD(DAY, -20, GETDATE())),
(1, 1, 199, DATEADD(DAY, -5, GETDATE())),
(2, 2, 299, DATEADD(DAY, -10, GETDATE())),
(4, 1, 199, DATEADD(DAY, -25, GETDATE()));
GO
