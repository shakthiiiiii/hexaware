// Practice project | Set-1-Bank-Account-Transfer
// MongoDB exercise

// Set 1: MongoDB multi-document bank transfer
const { MongoClient } = require("mongodb");

const uri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017/?replicaSet=rs0";
const client = new MongoClient(uri);

async function main() {
  await client.connect();
  const db = client.db("BankFundsMongoDB");
  const accounts = db.collection("accounts");
  const transfers = db.collection("transfers");

  await accounts.updateOne(
    { accountId: 101 },
    { $setOnInsert: { accountId: 101, name: "Anu", balance: 10000, status: "ACTIVE" } },
    { upsert: true }
  );
  await accounts.updateOne(
    { accountId: 102 },
    { $setOnInsert: { accountId: 102, name: "Bala", balance: 5000, status: "ACTIVE" } },
    { upsert: true }
  );

  const session = client.startSession();
  try {
    await session.withTransaction(async () => {
      const amount = 750;
      const sender = await accounts.findOne(
        { accountId: 101, status: "ACTIVE", balance: { $gte: amount } },
        { session }
      );
      const receiver = await accounts.findOne(
        { accountId: 102, status: "ACTIVE" },
        { session }
      );

      if (!sender) throw new Error("Sender is missing, blocked or has insufficient balance.");
      if (!receiver) throw new Error("Receiver account is missing or blocked.");

      const debit = await accounts.updateOne(
        { accountId: 101, status: "ACTIVE", balance: { $gte: amount } },
        { $inc: { balance: -amount } },
        { session }
      );
      if (debit.modifiedCount !== 1) throw new Error("Debit could not be completed.");

      const credit = await accounts.updateOne(
        { accountId: 102, status: "ACTIVE" },
        { $inc: { balance: amount } },
        { session }
      );
      if (credit.modifiedCount !== 1) throw new Error("Credit could not be completed.");

      await transfers.insertOne(
        { from: 101, to: 102, amount, createdAt: new Date() },
        { session }
      );
    });
    console.log("Transfer committed.");
  } catch (error) {
    console.error("Transfer aborted:", error.message);
  } finally {
    await session.endSession();
    await client.close();
  }
}

main().catch(console.error);

// Cost: transactions coordinate multiple documents. They add session/transaction
// bookkeeping, oplog and journal work, locking/conflict checks, memory use and latency.
// Keep transactions short. A single-document atomic update is cheaper when it is enough.
