-- Practice project | Set-2-Flight-Booking-Management
-- Transaction and reporting exercises

USE AirlineBookingDB;
GO

-- Add sample bookings with tied fares for ranking demonstration.
-- Seats 1B, 1C and 1D are available after the setup script.
INSERT INTO dbo.Bookings(FlightID, SeatID, PassengerID, Fare)
VALUES
(1, 12, 2, 4500.00),
(1, 13, 3, 5200.00),
(1, 14, 4, 4500.00),
(2, 21, 5, 6100.00);
UPDATE dbo.Seats SET SeatStatus = 'BOOKED' WHERE SeatID IN (12, 13, 14, 21);
GO

-- Task 3: RANK and DENSE_RANK show how tied fares are handled.
SELECT F.FlightNo, P.PassengerName, B.Fare,
       RANK() OVER (PARTITION BY B.FlightID ORDER BY B.Fare DESC) AS FareRank,
       DENSE_RANK() OVER (PARTITION BY B.FlightID ORDER BY B.Fare DESC) AS DenseFareRank
FROM dbo.Bookings B
JOIN dbo.Flights F ON B.FlightID = F.FlightID
JOIN dbo.Passengers P ON B.PassengerID = P.PassengerID
ORDER BY F.FlightNo, B.Fare DESC, P.PassengerName;
GO

-- Task 4: CTE and running revenue total for each flight.
;WITH FlightFareCTE AS
(
    SELECT B.BookingID, B.FlightID, F.FlightNo, P.PassengerName,
           B.Fare, B.BookingDate
    FROM dbo.Bookings B
    JOIN dbo.Flights F ON B.FlightID = F.FlightID
    JOIN dbo.Passengers P ON B.PassengerID = P.PassengerID
)
SELECT FlightNo, PassengerName, Fare,
       SUM(Fare) OVER
       (
           PARTITION BY FlightID
           ORDER BY BookingDate, BookingID
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS RunningFlightRevenue
FROM FlightFareCTE
ORDER BY FlightNo, BookingDate, BookingID;
