# Day7 – Shakthi

Adapted practice copy based on the supplied assignment. Review and run the scripts before submission.

# Day 7 – Joins, Subqueries and Lookups

This project contains all three assignment sets. Each set has:

- `setup.sql` – creates the SQL Server database, tables and sample records.
- `advanced_reports.sql` – contains the business queries and subqueries.
- `reports.js` – creates MongoDB collections, inserts sample documents and runs three `$lookup` pipelines.
- `join_selection_note.md` – explains the join choices.

## Requirements

- Microsoft SQL Server 2025 and SQL Server Management Studio (SSMS)
- MongoDB 8.0 and MongoDB Shell (`mongosh`)

## Run each set

1. Open the set's `setup.sql` in SSMS and execute it.
2. Open the same set's `advanced_reports.sql` in SSMS and execute it.
3. Open `reports.js` in `mongosh` and execute it.
4. Open `join_selection_note.md` to review the join choices.

Run the three sets separately. Each set uses a different database name in SQL Server and MongoDB.

## Database names

| Set | SQL Server | MongoDB |
|---|---|---|
| Logistics Shipment Analysis | `LogisticsDB` | `LogisticsMongoDB` |
| Bank Loan Portfolio | `BankLoanDB` | `BankLoanMongoDB` |
| Retail Returns and Refunds | `RetailReturnsDB` | `RetailReturnsMongoDB` |

## Important

The setup scripts drop and recreate their databases/collections so that sample data can be loaded again. Running a setup script removes the previous data in that project database/collection. Use these scripts only for this practice project.
