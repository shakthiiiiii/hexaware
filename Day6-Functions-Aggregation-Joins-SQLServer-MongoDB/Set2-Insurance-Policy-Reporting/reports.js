// Day6 | Shakthi | Adapted practice assignment
// Day 6 - Set 2: Claims Notes Aggregation Pipelines (MongoDB 8.0)

db = db.getSiblingDB("insurance_reporting_db");

db.claims_notes.drop();
db.claims_notes.insertMany([
  {
    claim_id: 901,
    status: "Settled",
    damage_category: "Windshield",
    lodged_at: new Date("2026-06-12T09:00:00Z"),
    settled_at: new Date("2026-06-16T09:00:00Z")
  },
  {
    claim_id: 902,
    status: "Settled",
    damage_category: "Hospitalization",
    lodged_at: new Date("2026-09-20T10:00:00Z"),
    settled_at: new Date("2026-09-26T10:00:00Z")
  },
  {
    claim_id: 903,
    status: "Under Review",
    damage_category: "Hospitalization",
    lodged_at: new Date("2026-09-28T12:00:00Z"),
    settled_at: null
  },
  {
    claim_id: 904,
    status: "Settled",
    damage_category: "Bumper",
    lodged_at: new Date("2026-09-01T08:00:00Z"),
    settled_at: new Date("2026-09-03T08:00:00Z")
  },
  {
    claim_id: 905,
    status: "Rejected",
    damage_category: "Water Damage",
    lodged_at: new Date("2026-09-10T08:00:00Z"),
    settled_at: null
  }
]);

// Pipeline 1: Claims per status
print("=== Pipeline 1: Claims per Status ===");
printjson(
  db.claims_notes.aggregate([
    { $group: { _id: "$status", count: { $sum: 1 } } },
    { $sort: { count: -1 } }
  ]).toArray()
);

// Pipeline 2: Average settlement time in days (for Settled claims)
print("=== Pipeline 2: Average Settlement Time (Days) ===");
printjson(
  db.claims_notes.aggregate([
    { $match: { status: "Settled", settled_at: { $ne: null } } },
    {
      $project: {
        settlement_days: {
          $divide: [{ $subtract: ["$settled_at", "$lodged_at"] }, 1000 * 60 * 60 * 24]
        }
      }
    },
    { $group: { _id: null, avg_settlement_days: { $avg: "$settlement_days" } } }
  ]).toArray()
);

// Pipeline 3: Top 3 damage categories
print("=== Pipeline 3: Top 3 Damage Categories ===");
printjson(
  db.claims_notes.aggregate([
    { $group: { _id: "$damage_category", count: { $sum: 1 } } },
    { $sort: { count: -1, _id: 1 } },
    { $limit: 3 }
  ]).toArray()
);
