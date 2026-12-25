-- Practice project | Set-2-Flight-Booking-Management
-- Transaction and reporting exercises

-- Set 2: Airline Seat Booking
IF DB_ID('AirlineBookingDB') IS NULL
    CREATE DATABASE AirlineBookingDB;
GO
USE AirlineBookingDB;
GO

DROP TABLE IF EXISTS dbo.Bookings;
DROP TABLE IF EXISTS dbo.Passengers;
DROP TABLE IF EXISTS dbo.Seats;
DROP TABLE IF EXISTS dbo.Flights;
GO

CREATE TABLE dbo.Flights
(
    FlightID INT PRIMARY KEY,
    FlightNo VARCHAR(10) NOT NULL UNIQUE,
    Origin VARCHAR(40) NOT NULL,
    Destination VARCHAR(40) NOT NULL
);

CREATE TABLE dbo.Seats
(
    SeatID INT PRIMARY KEY,
    FlightID INT NOT NULL,
    SeatNo VARCHAR(5) NOT NULL,
    SeatStatus VARCHAR(12) NOT NULL CHECK (SeatStatus IN ('AVAILABLE', 'BOOKED')),
    FOREIGN KEY (FlightID) REFERENCES dbo.Flights(FlightID),
    CONSTRAINT UQ_Seats_Flight_Seat UNIQUE (FlightID, SeatNo),
    CONSTRAINT UQ_Seats_Flight_SeatID UNIQUE (FlightID, SeatID)
);

CREATE TABLE dbo.Passengers
(
    PassengerID INT PRIMARY KEY,
    PassengerName VARCHAR(60) NOT NULL
);

CREATE TABLE dbo.Bookings
(
    BookingID INT IDENTITY(1,1) PRIMARY KEY,
    FlightID INT NOT NULL,
    SeatID INT NOT NULL UNIQUE,
    PassengerID INT NOT NULL,
    Fare DECIMAL(10,2) NOT NULL CHECK (Fare > 0),
    BookingDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (FlightID, SeatID) REFERENCES dbo.Seats(FlightID, SeatID),
    FOREIGN KEY (PassengerID) REFERENCES dbo.Passengers(PassengerID)
);
GO

INSERT INTO dbo.Flights VALUES
(1, 'HX101', 'Chennai', 'Delhi'),
(2, 'HX202', 'Bengaluru', 'Mumbai');

INSERT INTO dbo.Seats VALUES
(11, 1, '1A', 'AVAILABLE'), (12, 1, '1B', 'AVAILABLE'),
(13, 1, '1C', 'AVAILABLE'), (14, 1, '1D', 'AVAILABLE'),
(21, 2, '2A', 'AVAILABLE'), (22, 2, '2B', 'AVAILABLE');

INSERT INTO dbo.Passengers VALUES
(1, 'Anu'), (2, 'Bala'), (3, 'Charan'), (4, 'Divya'), (5, 'Ezhil');

-- Task 1: One booking is completed as one transaction.
DECLARE @flightIDValue INT = 1, @seatIDValue INT = 11, @passengerIDValue INT = 1, @fareValue DECIMAL(10,2) = 4500;
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Seats
    SET SeatStatus = 'BOOKED'
    WHERE FlightID = @flightIDValue AND SeatID = @seatIDValue AND SeatStatus = 'AVAILABLE';

    IF @@rOWCOUNTValue = 0
        THROW 51001, 'Selected seat is not available.', 1;

    INSERT INTO dbo.Bookings(FlightID, SeatID, PassengerID, Fare)
    VALUES (@flightIDValue, @seatIDValue, @passengerIDValue, @fareValue);

    COMMIT TRANSACTION;
    PRINT 'Seat booking completed.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('Booking failed: ', ERROR_MESSAGE());
END CATCH;
GO

-- Verify booking and seat state.
SELECT F.FlightNo, S.SeatNo, S.SeatStatus, P.PassengerName, B.Fare
FROM dbo.Bookings B
JOIN dbo.Flights F ON B.FlightID = F.FlightID
JOIN dbo.Seats S ON B.SeatID = S.SeatID
JOIN dbo.Passengers P ON B.PassengerID = P.PassengerID;
GO

/*
Concurrency demo instructions are in explanation.md.
The UPDATE ... WHERE SeatStatus='AVAILABLE' is an atomic conditional claim.
The UNIQUE constraint on Bookings.SeatID is the final duplicate-booking safeguard.
*/
