// Practice project | Set-2-Flight-Booking-Management
// MongoDB exercise

// Set 2: MongoDB atomic seat booking across two documents
const { MongoClient } = require("mongodb");

const uri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017/?replicaSet=rs0";
const client = new MongoClient(uri);

async function main() {
  await client.connect();
  const db = client.db("AirlineBookingMongoDB");
  const seats = db.collection("seats");
  const bookings = db.collection("bookings");

  await seats.updateOne(
    { flightId: 1, seatNo: "1A" },
    { $setOnInsert: { flightId: 1, seatNo: "1A", status: "AVAILABLE" } },
    { upsert: true }
  );
  await seats.createIndex({ flightId: 1, seatNo: 1 }, { unique: true });
  await bookings.createIndex({ flightId: 1, seatNo: 1 }, { unique: true });

  const session = client.startSession();
  try {
    await session.withTransaction(async () => {
      const seat = await seats.findOneAndUpdate(
        { flightId: 1, seatNo: "1A", status: "AVAILABLE" },
        { $set: { status: "BOOKED" } },
        { session, returnDocument: "after" }
      );

      if (!seat) throw new Error("Seat is already booked or does not exist.");

      await bookings.insertOne(
        {
          flightId: 1,
          seatNo: "1A",
          passengerName: "Anu",
          fare: 4500,
          bookedAt: new Date()
        },
        { session }
      );
    });
    console.log("Booking committed.");
  } catch (error) {
    console.error("Booking aborted:", error.message);
  } finally {
    await session.endSession();
    await client.close();
  }
}

main().catch(console.error);
