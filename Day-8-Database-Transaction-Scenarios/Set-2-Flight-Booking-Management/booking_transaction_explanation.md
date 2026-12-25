# Set 2 – Airline Seat Booking Explanation

## Handling simultaneous seat requests

Both requests try to change the same seat from `AVAILABLE` to `BOOKED`. The SQL uses a conditional update:

```sql
UPDATE dbo.Seats
SET SeatStatus = 'BOOKED'
WHERE SeatID = @SeatID AND SeatStatus = 'AVAILABLE';
```

Only the request that changes one row can insert a booking. The second request waits for the first writer when necessary, then updates zero rows and receives the unavailable-seat error. `Bookings.SeatID` is also UNIQUE, so the database rejects a duplicate booking even if application logic has a mistake.

## Two-session test – READ COMMITTED

Reset a test seat before starting:

```sql
USE AirlineBookingDB;
DELETE FROM dbo.Bookings WHERE SeatID = 12;
UPDATE dbo.Seats SET SeatStatus = 'AVAILABLE' WHERE SeatID = 12;
```

**Session 1:**

```sql
USE AirlineBookingDB;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
UPDATE dbo.Seats
SET SeatStatus = 'BOOKED'
WHERE SeatID = 12 AND SeatStatus = 'AVAILABLE';
SELECT @@ROWCOUNT AS RowsClaimed;
WAITFOR DELAY '00:00:10';
IF @@ROWCOUNT = 0
BEGIN
    ROLLBACK TRANSACTION;
    THROW 52001, 'Seat was already claimed.', 1;
END;
INSERT INTO dbo.Bookings(FlightID, SeatID, PassengerID, Fare)
VALUES (1, 12, 2, 4500);
COMMIT TRANSACTION;
```

**Session 2 – execute during the wait:**

```sql
USE AirlineBookingDB;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
UPDATE dbo.Seats
SET SeatStatus = 'BOOKED'
WHERE SeatID = 12 AND SeatStatus = 'AVAILABLE';
SELECT @@ROWCOUNT AS RowsClaimed;
IF @@ROWCOUNT = 1
    INSERT INTO dbo.Bookings(FlightID, SeatID, PassengerID, Fare)
    VALUES (1, 12, 3, 4500);
COMMIT TRANSACTION;
```

The first session to claim the row changes it to BOOKED. The other waits, then affects zero rows. **Important:** for a clean test, check `@@ROWCOUNT` immediately after the UPDATE (as the second session does); the main application script already does this. In Session 1, store the row count in a variable before the WAIT if you use this demonstration literally.

## Two-session test – SERIALIZABLE

Reset SeatID 12 again, then use the same two-session pattern but change both session isolation statements to:

```sql
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
```

Keep the conditional UPDATE and transaction open during the wait. SERIALIZABLE uses stronger range/key locking and may block competing reads or writes for longer. The second session still cannot claim the same seat. The unique constraint remains the final protection.

## RANK versus DENSE_RANK

Both functions give the same rank to tied fares. `RANK()` leaves gaps after ties (for example 1, 1, 3). `DENSE_RANK()` does not leave gaps (1, 1, 2).

## Ranking with a CTE and running total

The CTE `FlightFareCTE` first gives a readable named result containing each booking, flight, passenger and fare. `SUM(Fare) OVER (PARTITION BY FlightID ORDER BY BookingDate, BookingID ...)` adds fares in booking order and restarts the running total for each flight.

## MongoDB transaction

The JavaScript transaction changes the seat document and inserts a booking document in one session transaction. If either operation fails, the transaction is aborted, so neither change is committed. A replica set is required for multi-document transactions.
