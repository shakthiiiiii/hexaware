// Practice project | Set-3-Store-Inventory-Reservation
// MongoDB exercise

// Set 3: Single-document atomic stock reservation with $inc
const { MongoClient } = require("mongodb");

const uri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017/?replicaSet=rs0";
const client = new MongoClient(uri);

async function main() {
  await client.connect();
  const db = client.db("RetailReservationMongoDB");
  const products = db.collection("products");

  await products.updateOne(
    { productId: 1 },
    { $setOnInsert: { productId: 1, productName: "Laptop", stock: 10 } },
    { upsert: true }
  );

  const quantity = 2;
  const result = await products.updateOne(
    { productId: 1, stock: { $gte: quantity } },
    { $inc: { stock: -quantity } }
  );

  if (result.modifiedCount === 1) {
    console.log("Stock reserved. Updated product:", await products.findOne({ productId: 1 }));
  } else {
    console.log("Insufficient stock. No stock was changed.");
  }

  await client.close();
}

main().catch(async (error) => {
  console.error(error);
  await client.close();
});
