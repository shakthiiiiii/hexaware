// Day6 | Shakthi | Adapted practice assignment
// Day 6 - Set 3: Usage Events Aggregation Pipelines (MongoDB 8.0)

db = db.getSiblingDB("telecom_reporting_db");

db.usage_events.drop();
db.usage_events.insertMany([
  { sub_id: 101, cell_tower: "TWR-MAA-01", session_sec: 180, data_mb: 120, event_at: new Date("2026-09-10T10:15:00Z") },
  { sub_id: 102, cell_tower: "TWR-MAA-01", session_sec: 300, data_mb: 250, event_at: new Date("2026-09-10T10:45:00Z") },
  { sub_id: 103, cell_tower: "TWR-BLR-02", session_sec: 600, data_mb: 800, event_at: new Date("2026-09-10T11:20:00Z") },
  { sub_id: 104, cell_tower: "TWR-MAA-01", session_sec: 240, data_mb: 310, event_at: new Date("2026-09-10T11:50:00Z") }
]);

// Pipeline 1: Hourly usage (total data_mb and event count per hour)
print("=== Pipeline 1: Hourly Usage ===");
printjson(
  db.usage_events.aggregate([
    {
      $group: {
        _id: { $dateToString: { format: "%Y-%m-%d %H:00", date: "$event_at" } },
        total_mb: { $sum: "$data_mb" },
        events: { $sum: 1 }
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

// Pipeline 2: Average session length (seconds)
print("=== Pipeline 2: Average Session Length ===");
printjson(
  db.usage_events.aggregate([
    { $group: { _id: null, avg_session_sec: { $avg: "$session_sec" } } }
  ]).toArray()
);

// Pipeline 3: Busiest cell tower
print("=== Pipeline 3: Busiest Cell Tower ===");
printjson(
  db.usage_events.aggregate([
    { $group: { _id: "$cell_tower", event_count: { $sum: 1 }, total_mb: { $sum: "$data_mb" } } },
    { $sort: { event_count: -1, total_mb: -1 } },
    { $limit: 1 }
  ]).toArray()
);
