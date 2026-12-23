# SQL Server vs. MongoDB Operations Comparison – Set 1

| Operation | SQL Server 2025 (T-SQL) | MongoDB 8.0 (`mongosh`) |
|---|---|---|
| **Define Structure** | `CREATE TABLE ...` with `PK`, `FK`, `CHECK`, `UNIQUE`, `DEFAULT` | `db.createCollection("reviews", { validator: { $jsonSchema: ... } })` |
| **Insert Records** | `INSERT INTO table (...) VALUES (...), (...)` | `db.reviews.insertMany([ {...}, {...} ])` |
| **Retrieve Records** | `SELECT ... FROM ... WHERE ...` | `db.reviews.find({ sku: "SKU-101" })` |
| **Update Records** | `UPDATE Suppliers SET ... WHERE supplier_id = 1` | `db.reviews.updateOne({ ... }, { $set: { ... } })` |
| **Delete Records** | `DELETE FROM Products WHERE is_discontinued = 1` | `db.reviews.deleteOne({ ... })` |
