# Set 1 – Isolation Levels

## READ COMMITTED

READ COMMITTED is SQL Server's usual default isolation level. A query cannot read another transaction's uncommitted changes (dirty reads are prevented). With lock-based READ COMMITTED, shared read locks are normally released after the statement. A later statement in the same transaction can therefore see a newer committed value.

## SNAPSHOT

SNAPSHOT gives a transaction a consistent version of data as it existed when that transaction began. Reads generally do not block writers and writers generally do not block readers. If two snapshot transactions try to update the same row, SQL Server can report an update conflict; the application must retry or fail safely.

SNAPSHOT must be enabled once by a database administrator:

```sql
ALTER DATABASE BankFundsDB SET ALLOW_SNAPSHOT_ISOLATION ON;
```

## Two-session demonstration

Run the following setup once:

```sql
USE BankFundsDB;
UPDATE dbo.Accounts SET Balance = 10000 WHERE AccountID = 101;
```

### READ COMMITTED test

**Session 1 – run first:**

```sql
USE BankFundsDB;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
SELECT Balance FROM dbo.Accounts WHERE AccountID = 101;
WAITFOR DELAY '00:00:10';
SELECT Balance FROM dbo.Accounts WHERE AccountID = 101;
COMMIT;
```

**Session 2 – run during the 10-second wait in Session 1:**

```sql
USE BankFundsDB;
UPDATE dbo.Accounts SET Balance = Balance + 500 WHERE AccountID = 101;
```

Expected behaviour: Session 2 can update and commit while Session 1 waits. Session 1's second SELECT can show the new committed balance because READ COMMITTED does not promise a transaction-wide snapshot. The first SELECT sees the earlier committed value.

### SNAPSHOT test

First enable SNAPSHOT as shown above. Reset the balance if desired.

**Session 1 – run first:**

```sql
USE BankFundsDB;
SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
BEGIN TRANSACTION;
SELECT Balance FROM dbo.Accounts WHERE AccountID = 101;
WAITFOR DELAY '00:00:10';
SELECT Balance FROM dbo.Accounts WHERE AccountID = 101;
COMMIT;
```

**Session 2 – run during the wait:**

```sql
USE BankFundsDB;
UPDATE dbo.Accounts SET Balance = Balance + 500 WHERE AccountID = 101;
```

Expected behaviour: Session 2 can commit. Both reads in Session 1 show the same transaction-start version, even though Session 2 has committed a newer value.

## Difference

| READ COMMITTED | SNAPSHOT |
|---|---|
| Prevents dirty reads. | Prevents dirty reads and gives a transaction-level consistent view. |
| A later statement may see a newly committed change. | Repeated reads see the same committed version from transaction start. |
| Uses locking by default; READ_COMMITTED_SNAPSHOT can change read behaviour to row versioning. | Uses row versions and requires `ALLOW_SNAPSHOT_ISOLATION ON`. |
| Shorter-lived read locks in the usual lock-based mode. | Version store uses storage and cleanup resources. |

The expected results above describe the isolation rules; run both sessions in SSMS to observe them on your own instance.
