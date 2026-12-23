// Day7 | Shakthi | Adapted practice assignment
use("BankLoanMongoDB");

db.customers.drop();
db.branches.drop();
db.loans.drop();
db.repayments.drop();
db.guarantors.drop();

db.createCollection("customers");
db.createCollection("branches");
db.createCollection("loans");
db.createCollection("repayments");
db.createCollection("guarantors");

function daysAgo(n) {
  return new Date(Date.now() - n * 24 * 60 * 60 * 1000);
}

db.customers.insertMany([
  { _id: 201, customerName: "Rajesh Sharma", city: "Mumbai", phone: "9820200201", email: "rajesh@example.com" },
  { _id: 202, customerName: "Anita Desai", city: "Pune", phone: "9822200202", email: "anita@example.com" },
  { _id: 203, customerName: "Vikram Patel", city: "Ahmedabad", phone: "9825200203", email: "vikram@example.com" },
  { _id: 204, customerName: "Kavita Rao", city: "Bengaluru", phone: "9845200204", email: "kavita@example.com" },
  { _id: 205, customerName: "Suresh Nair", city: "Chennai", phone: "9840200205", email: "suresh@example.com" },
  { _id: 206, customerName: "Pooja Mehta", city: "Mumbai", phone: "9820200206", email: "pooja@example.com" },
  { _id: 207, customerName: "Manoj Verma", city: "Delhi", phone: "9811200207", email: "manoj@example.com" }
]);

db.branches.insertMany([
  { _id: 1, branchName: "Mumbai Main Branch", city: "Mumbai", ifscCode: "BANK0001001" },
  { _id: 2, branchName: "Pune Central Branch", city: "Pune", ifscCode: "BANK0001002" },
  { _id: 3, branchName: "Bengaluru Tech Branch", city: "Bengaluru", ifscCode: "BANK0001003" },
  { _id: 4, branchName: "Chennai South Branch", city: "Chennai", ifscCode: "BANK0001004" },
  { _id: 5, branchName: "Jaipur City Branch", city: "Jaipur", ifscCode: "BANK0001005" }
]);

db.loans.insertMany([
  { _id: 5001, customerId: 201, branchId: 1, loanType: "Home Loan", loanAmount: 2500000, interestRate: 8.5, startDate: daysAgo(360), status: "Active", overdueInstalments: 0 },
  { _id: 5002, customerId: 201, branchId: 2, loanType: "Auto Loan", loanAmount: 800000, interestRate: 9.2, startDate: daysAgo(240), status: "Active", overdueInstalments: 1 },
  { _id: 5003, customerId: 202, branchId: 1, loanType: "Business Loan", loanAmount: 1500000, interestRate: 10.5, startDate: daysAgo(300), status: "Overdue", overdueInstalments: 4 },
  { _id: 5004, customerId: 202, branchId: 3, loanType: "Personal Loan", loanAmount: 300000, interestRate: 12.0, startDate: daysAgo(200), status: "Active", overdueInstalments: 0 },
  { _id: 5005, customerId: 203, branchId: 1, loanType: "Personal Loan", loanAmount: 400000, interestRate: 11.5, startDate: daysAgo(270), status: "Overdue", overdueInstalments: 5 },
  { _id: 5006, customerId: 204, branchId: 2, loanType: "Home Loan", loanAmount: 3200000, interestRate: 8.4, startDate: daysAgo(400), status: "Active", overdueInstalments: 0 },
  { _id: 5007, customerId: 205, branchId: 3, loanType: "Education Loan", loanAmount: 600000, interestRate: 9.0, startDate: daysAgo(90), status: "Pending", overdueInstalments: 0 },
  { _id: 5008, customerId: 206, branchId: 2, loanType: "Business Loan", loanAmount: 1200000, interestRate: 10.75, startDate: daysAgo(320), status: "Overdue", overdueInstalments: 4 },
  { _id: 5009, customerId: 207, branchId: 1, loanType: "Auto Loan", loanAmount: 900000, interestRate: 9.5, startDate: daysAgo(180), status: "Closed", overdueInstalments: 0 }
]);

db.repayments.insertMany([
  { _id: 1, loanId: 5001, paymentDate: daysAgo(75), amountPaid: 25000, paymentMode: "ECS" },
  { _id: 2, loanId: 5001, paymentDate: daysAgo(45), amountPaid: 25000, paymentMode: "ECS" },
  { _id: 3, loanId: 5001, paymentDate: daysAgo(15), amountPaid: 25000, paymentMode: "UPI" },
  { _id: 4, loanId: 5002, paymentDate: daysAgo(20), amountPaid: 18000, paymentMode: "NEFT" },
  { _id: 5, loanId: 5003, paymentDate: daysAgo(120), amountPaid: 30000, paymentMode: "ECS" },
  { _id: 6, loanId: 5003, paymentDate: daysAgo(90), amountPaid: 30000, paymentMode: "ECS" },
  { _id: 7, loanId: 5004, paymentDate: daysAgo(80), amountPaid: 12000, paymentMode: "UPI" },
  { _id: 8, loanId: 5005, paymentDate: daysAgo(95), amountPaid: 15000, paymentMode: "Cash" },
  { _id: 9, loanId: 5006, paymentDate: daysAgo(50), amountPaid: 32000, paymentMode: "ECS" },
  { _id: 10, loanId: 5006, paymentDate: daysAgo(10), amountPaid: 32000, paymentMode: "ECS" },
  { _id: 11, loanId: 5008, paymentDate: daysAgo(110), amountPaid: 28000, paymentMode: "NEFT" },
  { _id: 12, loanId: 5009, paymentDate: daysAgo(30), amountPaid: 45000, paymentMode: "NEFT" },
  { _id: 13, loanId: 5009, paymentDate: daysAgo(5), amountPaid: 45000, paymentMode: "UPI" }
]);

db.guarantors.insertMany([
  { _id: 301, guarantorName: "Vikram Patel", phone: "9825200203", customerId: 203, loansGuaranteed: [5001] },
  { _id: 302, guarantorName: "Kavita Rao", phone: "9845200204", customerId: 204, loansGuaranteed: [5003] },
  { _id: 303, guarantorName: "Ramesh Iyer", phone: "9840999303", customerId: null, loansGuaranteed: [5005] },
  { _id: 304, guarantorName: "Sunita Joshi", phone: "9822999304", customerId: null, loansGuaranteed: [5007] },
  { _id: 305, guarantorName: "Rajesh Sharma", phone: "9820200201", customerId: 201, loansGuaranteed: [5006] }
]);

print("\n--- Pipeline 1: Loans with Customer Information ---");
printjson(
  db.loans.aggregate([
    {
      $lookup: {
        from: "customers",
        localField: "customerId",
        foreignField: "_id",
        as: "customerInfo"
      }
    },
    { $unwind: "$customerInfo" },
    {
      $project: {
        _id: 1,
        customerName: "$customerInfo.customerName",
        city: "$customerInfo.city",
        loanType: 1,
        loanAmount: 1,
        status: 1,
        overdueInstalments: 1
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

print("\n--- Pipeline 2: Loans with Repayment Information ---");
printjson(
  db.loans.aggregate([
    {
      $lookup: {
        from: "repayments",
        localField: "_id",
        foreignField: "loanId",
        as: "repaymentHistory"
      }
    },
    {
      $project: {
        _id: 1,
        loanType: 1,
        loanAmount: 1,
        status: 1,
        repaymentCount: { $size: "$repaymentHistory" },
        totalRepaid: { $sum: "$repaymentHistory.amountPaid" },
        repaymentHistory: { paymentDate: 1, amountPaid: 1, paymentMode: 1 }
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

print("\n--- Pipeline 3: Last Repayment for Each Loan ---");
printjson(
  db.loans.aggregate([
    {
      $lookup: {
        from: "repayments",
        let: { loan_id: "$_id" },
        pipeline: [
          { $match: { $expr: { $eq: ["$loanId", "$$loan_id"] } } },
          { $sort: { paymentDate: -1 } },
          { $limit: 1 }
        ],
        as: "lastRepayment"
      }
    },
    {
      $unwind: {
        path: "$lastRepayment",
        preserveNullAndEmptyArrays: true
      }
    },
    {
      $project: {
        _id: 1,
        loanType: 1,
        loanAmount: 1,
        status: 1,
        lastPaymentDate: { $ifNull: ["$lastRepayment.paymentDate", "No Repayment Yet"] },
        lastAmountPaid: { $ifNull: ["$lastRepayment.amountPaid", 0] },
        lastPaymentMode: { $ifNull: ["$lastRepayment.paymentMode", "-"] }
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);
