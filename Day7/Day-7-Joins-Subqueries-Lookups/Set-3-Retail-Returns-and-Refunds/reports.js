// Day7 | Shakthi | Adapted practice assignment
use("RetailReturnsMongoDB");

db.customers.drop();
db.products.drop();
db.stores.drop();
db.returns.drop();
db.refunds.drop();
db.returnFeedback.drop();

db.createCollection("customers");
db.createCollection("products");
db.createCollection("stores");
db.createCollection("returns");
db.createCollection("refunds");
db.createCollection("returnFeedback");

db.customers.insertMany([
  { _id: 301, customerName: "Neha Kapoor", city: "Delhi", email: "neha@example.com" },
  { _id: 302, customerName: "Amit Joshi", city: "Mumbai", email: "amit@example.com" },
  { _id: 303, customerName: "Divya Reddy", city: "Hyderabad", email: "divya@example.com" },
  { _id: 304, customerName: "Rohan Nair", city: "Bengaluru", email: "rohan@example.com" },
  { _id: 305, customerName: "Sanya Gupta", city: "Delhi", email: "sanya@example.com" },
  { _id: 306, customerName: "Arjun Malhotra", city: "Mumbai", email: "arjun@example.com" },
  { _id: 307, customerName: "Kiran Verma", city: "Chennai", email: "kiran@example.com" }
]);

db.products.insertMany([
  { _id: 1, productName: "Wireless Headphones", category: "Electronics", unitPrice: 2500 },
  { _id: 2, productName: "Smart Watch", category: "Electronics", unitPrice: 4500 },
  { _id: 3, productName: "Cotton Shirt", category: "Apparel", unitPrice: 1200 },
  { _id: 4, productName: "Running Shoes", category: "Footwear", unitPrice: 3200 },
  { _id: 5, productName: "Backpack", category: "Accessories", unitPrice: 1500 },
  { _id: 6, productName: "Water Bottle", category: "Accessories", unitPrice: 600 }
]);

db.stores.insertMany([
  { _id: 1, storeName: "Delhi Connaught Store", city: "Delhi", region: "North" },
  { _id: 2, storeName: "Noida Mall Store", city: "Noida", region: "North" },
  { _id: 3, storeName: "Jaipur Plaza Store", city: "Jaipur", region: "North" },
  { _id: 4, storeName: "Mumbai Bandra Store", city: "Mumbai", region: "West" },
  { _id: 5, storeName: "Pune West Store", city: "Pune", region: "West" }
]);

db.returns.insertMany([
  { _id: 1, saleId: 1, customerId: 301, productId: 1, storeId: 1, returnDate: ISODate("2026-10-18"), returnQty: 2, reason: "Defective audio" },
  { _id: 2, saleId: 2, customerId: 302, productId: 1, storeId: 4, returnDate: ISODate("2026-10-19"), returnQty: 2, reason: "Wrong color" },
  { _id: 3, saleId: 3, customerId: 303, productId: 2, storeId: 2, returnDate: ISODate("2026-10-20"), returnQty: 1, reason: "Battery issue" },
  { _id: 4, saleId: 4, customerId: 305, productId: 2, storeId: 1, returnDate: ISODate("2026-10-21"), returnQty: 1, reason: "Screen scratch" },
  { _id: 5, saleId: 10, customerId: 301, productId: 2, storeId: 1, returnDate: ISODate("2026-10-22"), returnQty: 1, reason: "Changed mind" },
  { _id: 6, saleId: 5, customerId: 304, productId: 3, storeId: 3, returnDate: ISODate("2026-10-23"), returnQty: 2, reason: "Size mismatch" },
  { _id: 7, saleId: 6, customerId: 306, productId: 3, storeId: 4, returnDate: ISODate("2026-10-24"), returnQty: 1, reason: "Fabric issue" },
  { _id: 8, saleId: 7, customerId: 302, productId: 4, storeId: 4, returnDate: ISODate("2026-10-25"), returnQty: 2, reason: "Too tight" },
  { _id: 9, saleId: 8, customerId: 301, productId: 5, storeId: 5, returnDate: ISODate("2026-10-26"), returnQty: 1, reason: "Zipper defect" }
]);

db.refunds.insertMany([
  { _id: 1, returnId: 1, refundDate: ISODate("2026-10-20"), refundAmount: 5000, refundMethod: "Card", refundStatus: "Completed" },
  { _id: 2, returnId: 2, refundDate: ISODate("2026-10-21"), refundAmount: 5000, refundMethod: "UPI", refundStatus: "Completed" },
  { _id: 3, returnId: 3, refundDate: ISODate("2026-10-22"), refundAmount: 4500, refundMethod: "Card", refundStatus: "Completed" },
  { _id: 4, returnId: 5, refundDate: ISODate("2026-10-24"), refundAmount: 4500, refundMethod: "Wallet", refundStatus: "Completed" },
  { _id: 5, returnId: 6, refundDate: ISODate("2026-10-25"), refundAmount: 2400, refundMethod: "UPI", refundStatus: "Completed" },
  { _id: 6, returnId: 8, refundDate: ISODate("2026-10-27"), refundAmount: 6400, refundMethod: "Bank Transfer", refundStatus: "Completed" },
  { _id: 7, returnId: 9, refundDate: ISODate("2026-10-28"), refundAmount: 1500, refundMethod: "Card", refundStatus: "Completed" }
]);

db.returnFeedback.insertMany([
  { _id: 1, returnId: 1, submittedByCustomerId: 301, rating: 4, comments: "Refund was fast and smooth.", feedbackDate: ISODate("2026-10-22") },
  { _id: 2, returnId: 2, submittedByCustomerId: 302, rating: 5, comments: "Easy return process at store.", feedbackDate: ISODate("2026-10-23") },
  { _id: 3, returnId: 3, submittedByCustomerId: 303, rating: 3, comments: "Took a few days to inspect.", feedbackDate: ISODate("2026-10-24") },
  { _id: 4, returnId: 4, submittedByCustomerId: null, rating: 2, comments: "Anonymous feedback: waiting for refund.", feedbackDate: ISODate("2026-10-25") },
  { _id: 5, returnId: 6, submittedByCustomerId: 304, rating: 4, comments: "Helpful store staff.", feedbackDate: ISODate("2026-10-27") }
]);

print("\n--- Pipeline 1: Returns with Return Feedback ---");
printjson(
  db.returns.aggregate([
    {
      $lookup: {
        from: "returnFeedback",
        localField: "_id",
        foreignField: "returnId",
        as: "feedback"
      }
    },
    {
      $project: {
        _id: 1,
        reason: 1,
        returnQty: 1,
        feedbackCount: { $size: "$feedback" },
        feedback: { rating: 1, comments: 1, submittedByCustomerId: 1 }
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

print("\n--- Pipeline 2: Returns with Customer and Product Details ---");
printjson(
  db.returns.aggregate([
    {
      $lookup: {
        from: "customers",
        localField: "customerId",
        foreignField: "_id",
        as: "customer"
      }
    },
    { $unwind: "$customer" },
    {
      $lookup: {
        from: "products",
        localField: "productId",
        foreignField: "_id",
        as: "product"
      }
    },
    { $unwind: "$product" },
    {
      $lookup: {
        from: "returnFeedback",
        localField: "_id",
        foreignField: "returnId",
        as: "feedback"
      }
    },
    {
      $project: {
        _id: 1,
        customerName: "$customer.customerName",
        city: "$customer.city",
        productName: "$product.productName",
        category: "$product.category",
        returnQty: 1,
        reason: 1,
        feedback: 1
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

print("\n--- Pipeline 3: Refunds with Return and Customer Info ---");
printjson(
  db.refunds.aggregate([
    {
      $lookup: {
        from: "returns",
        localField: "returnId",
        foreignField: "_id",
        as: "returnInfo"
      }
    },
    { $unwind: "$returnInfo" },
    {
      $lookup: {
        from: "customers",
        localField: "returnInfo.customerId",
        foreignField: "_id",
        as: "customerInfo"
      }
    },
    { $unwind: "$customerInfo" },
    {
      $lookup: {
        from: "returnFeedback",
        localField: "returnInfo._id",
        foreignField: "returnId",
        as: "feedback"
      }
    },
    {
      $project: {
        _id: 1,
        refundDate: 1,
        refundAmount: 1,
        refundMethod: 1,
        refundStatus: 1,
        returnId: "$returnInfo._id",
        reason: "$returnInfo.reason",
        customerName: "$customerInfo.customerName",
        customerCity: "$customerInfo.city",
        feedback: 1
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);
