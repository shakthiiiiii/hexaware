# Normalisation, ER Diagram & DROP/TRUNCATE/DELETE – Set 2 (Bank Branch)

## 1. 3NF / BCNF Normalisation & Keys
- **Branches**(`branch_id` PK, `branch_code` Candidate Key/UQ, `branch_name`, `city`)
- **RelationshipManagers**(`rm_id` PK, `emp_code` Candidate Key/UQ, `full_name`, `branch_id` FK)
- **Customers**(`customer_id` PK, `full_name`, `address`, `pan_number` Candidate Key/UQ)
- **Accounts**(`account_id` PK, `account_number` Candidate Key/UQ, `customer_id` FK, `branch_id` FK, `rm_id` FK, `account_type`, `balance`, `opened_date`)
- **Transactions**(`tx_id` PK, `account_id` FK, `tx_date`, `tx_type`, `amount`, `description`) — composite key `(account_id, tx_date, tx_id)` uniquely orders statement entries.

### Cascading Rules Justification
- `Accounts → Customers / Branches / RM` use `ON DELETE NO ACTION` so deleting a customer or branch never silently wipes out regulated financial account records.
- `Transactions → Accounts` uses `ON DELETE CASCADE` only if an un-activated test account is removed before posting.

## 2. ER Diagram

```mermaid
erDiagram
    BRANCHES ||--o{ RELATIONSHIP_MANAGERS : employs
    BRANCHES ||--o{ ACCOUNTS : hosts
    CUSTOMERS ||--o{ ACCOUNTS : owns
    RELATIONSHIP_MANAGERS ||--o{ ACCOUNTS : manages
    ACCOUNTS ||--o{ TRANSACTIONS : records
```

## 3. DROP vs. TRUNCATE vs. DELETE (SQL Server 2025)

| Command | Category | Removes | Resets `IDENTITY`? | Rollback (`BEGIN TRAN ... ROLLBACK`) |
|---|---|---|---|---|
| `DELETE` | DML | Selected or all rows | **No** (continues from last value) | Yes |
| `TRUNCATE` | DDL | All rows (deallocates pages) | **Yes** (resets to seed `1`) | Yes in SQL Server inside explicit `TRAN` |
| `DROP` | DDL | Table schema + all data | N/A (table no longer exists) | Yes in SQL Server inside explicit `TRAN`, otherwise permanent |
