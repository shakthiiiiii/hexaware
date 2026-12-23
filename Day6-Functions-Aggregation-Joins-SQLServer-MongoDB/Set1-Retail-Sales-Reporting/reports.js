// Day6 | Shakthi | Adapted practice assignment
// Day 6 - Set 1: Retail Sales Reporting Aggregations (MongoDB 8.0)

db = db.getSiblingDB("retail_sales_db");

db.orders.drop();
db.orders.insertMany([
  {
    order_id: 1001,
    customer_id: 1,
    city: "Chennai",
    order_date: new Date("2026-08-10"),
    status: "PAID",
    items: [
      { product_id: 101, product_name: "USB-C Hub", revenue: 2900 },
      { product_id: 104, product_name: "Coffee Mug", revenue: 400 }
    ]
  },
  {
    order_id: 1002,
    customer_id: 1,
    city: "Chennai",
    order_date: new Date("2026-08-22"),
    status: "PAID",
    items: [{ product_id: 102, product_name: "Mechanical Keyb", revenue: 3300 }]
  },
  {
    order_id: 1003,
    customer_id: 1,
    city: "Chennai",
    order_date: new Date("2026-09-05"),
    status: "PAID",
    items: [{ product_id: 103, product_name: "Desk Lamp", revenue: 2400 }]
  },
  {
    order_id: 1004,
    customer_id: 1,
    city: "Chennai",
    order_date: new Date("2026-09-18"),
    status: "PAID",
    items: [{ product_id: 106, product_name: "Wireless Mouse", revenue: 2550 }]
  },
  {
    order_id: 1005,
    customer_id: 2,
    city: "Bengaluru",
    order_date: new Date("2026-09-18"),
    status: "PAID",
    items: [{ product_id: 102, product_name: "Mechanical Keyb", revenue: 7000 }]
  },
  {
    order_id: 1006,
    customer_id: 3,
    city: "Hyderabad",
    order_date: new Date("2026-09-25"),
    status: "UNPAID",
    items: [{ product_id: 105, product_name: "Notebook Pack", revenue: 1000 }]
  }
]);

// Pipeline 1: Month-wise sales (paid orders)
print("=== Pipeline 1: Month-wise Sales ===");
printjson(
  db.orders.aggregate([
    { $match: { status: "PAID" } },
    { $unwind: "$items" },
    {
      $group: {
        _id: { $dateToString: { format: "%Y-%m", date: "$order_date" } },
        monthly_sales: { $sum: "$items.revenue" }
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

// Pipeline 2: Top products by revenue
print("=== Pipeline 2: Top Products by Revenue ===");
printjson(
  db.orders.aggregate([
    { $match: { status: { $in: ["PAID", "UNPAID"] } } },
    { $unwind: "$items" },
    {
      $group: {
        _id: "$items.product_name",
        total_revenue: { $sum: "$items.revenue" }
      }
    },
    { $sort: { total_revenue: -1 } },
    { $limit: 5 }
  ]).toArray()
);

// Pipeline 3: Average basket value per city
print("=== Pipeline 3: Average Basket Value per City ===");
printjson(
  db.orders.aggregate([
    { $match: { status: "PAID" } },
    { $addFields: { order_total: { $sum: "$items.revenue" } } },
    {
      $group: {
        _id: "$city",
        avg_basket_value: { $avg: "$order_total" }
      }
    },
    { $sort: { avg_basket_value: -1 } }
  ]).toArray()
);
