use("InsuranceMongo");

db.customer_communications.drop();

db.customer_communications.insertMany([
  { customerId: 1, type: "Complaint", message: "Claim update needed", resolved: false, createdAt: new Date() },
  { customerId: 2, type: "Complaint", message: "Premium amount query", resolved: false, createdAt: new Date() },
  { customerId: 3, type: "Complaint", message: "Address updated", resolved: true, createdAt: new Date() },
  { customerId: 1, type: "General", message: "Policy reminder", resolved: false, createdAt: new Date() }
]);

db.unresolved_complaints.drop();

db.createView(
  "unresolved_complaints",
  "customer_communications",
  [
    { $match: { type: "Complaint", resolved: false } },
    { $project: { _id: 0, customerId: 1, message: 1, createdAt: 1 } },
    { $sort: { createdAt: -1 } }
  ]
);

db.unresolved_complaints.find();
