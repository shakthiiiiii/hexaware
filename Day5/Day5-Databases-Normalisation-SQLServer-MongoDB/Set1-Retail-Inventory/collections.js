// Day5 | Shakthi | Adapted practice assignment
// Day 5 - Set 1: MongoDB 8.0 Collections & CRUD (mongosh)
//
// Why MongoDB for these datasets:
// - Product reviews: Free-text comments, optional images, and varying rating attributes fit flexible JSON documents without schema migrations.
// - Search activity: High-volume, append-heavy clickstream events with varying filter keys scale better as schemaless documents than rigid relational rows.

db = db.getSiblingDB("retail_inventory_db");

// Create reviews collection with $jsonSchema validator
db.createCollection("reviews", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["sku", "customer_id", "rating", "comment", "created_at"],
      properties: {
        sku: { bsonType: "string" },
        customer_id: { bsonType: "string" },
        rating: { bsonType: "int", minimum: 1, maximum: 5 },
        comment: { bsonType: "string", minLength: 3 },
        verified_purchase: { bsonType: "bool" },
        created_at: { bsonType: "date" }
      }
    }
  }
});

// 1. insertMany
db.reviews.insertMany([
  {
    sku: "SKU-101",
    customer_id: "CUST-01",
    rating: NumberInt(5),
    comment: "Charges phone super fast and stays cool.",
    verified_purchase: true,
    created_at: new Date("2026-10-12T10:15:00Z")
  },
  {
    sku: "SKU-101",
    customer_id: "CUST-02",
    rating: NumberInt(4),
    comment: "Good build quality, cable could be longer.",
    verified_purchase: true,
    created_at: new Date("2026-10-13T14:20:00Z")
  },
  {
    sku: "SKU-102",
    customer_id: "CUST-03",
    rating: NumberInt(5),
    comment: "Fragrant long-grain rice, great packaging.",
    verified_purchase: false,
    created_at: new Date("2026-10-14T09:05:00Z")
  }
]);

// 2. find
print("=== All reviews for SKU-101 ===");
printjson(db.reviews.find({ sku: "SKU-101" }).toArray());

// 3. updateOne
db.reviews.updateOne(
  { sku: "SKU-101", customer_id: "CUST-02" },
  { $set: { rating: NumberInt(5), comment: "Updated: Works great with my laptop too!" } }
);

// 4. deleteOne
db.reviews.deleteOne({ sku: "SKU-102", customer_id: "CUST-03" });

print("=== Final reviews collection ===");
printjson(db.reviews.find().toArray());
