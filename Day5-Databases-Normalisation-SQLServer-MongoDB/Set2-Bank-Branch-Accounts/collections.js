// Day5 | Shakthi | Adapted practice assignment
// Day 5 - Set 2: Capped Collection for Customer Activity Logs (MongoDB 8.0)

db = db.getSiblingDB("bank_branch_db");

// Create capped collection (max 1 MB, max 1000 documents)
db.createCollection("customer_activity_logs", {
  capped: true,
  size: 1048576,
  max: 1000
});

// Insert 20 activity log documents
const logs = [];
for (let i = 1; i <= 20; i++) {
  const custId = i % 2 === 0 ? "CUST-101" : "CUST-102";
  const eventType = i % 3 === 0 ? "TRANSFER" : "LOGIN";
  logs.push({
    customer_id: custId,
    event_type: eventType,
    ip_address: `10.0.1.${10 + i}`,
    device: i % 2 === 0 ? "iOS App" : "Web Browser",
    created_at: new Date(Date.UTC(2026, 9, 14, 9, i, 0))
  });
}
db.customer_activity_logs.insertMany(logs);

// Query the last 5 login events for CUST-101
print("=== Last 5 LOGIN events for CUST-101 ===");
printjson(
  db.customer_activity_logs
    .find({ customer_id: "CUST-101", event_type: "LOGIN" })
    .sort({ created_at: -1 })
    .limit(5)
    .toArray()
);
