-- Day5 | Shakthi | Adapted practice assignment
-- Day 5 - Set 2: Seed Data, DROP/TRUNCATE/DELETE Demo & Queries (SQL Server 2025)

USE BankBranchDB;
GO

-- 1. Insert sample records
INSERT INTO Branches (branch_code, branch_name, city) VALUES
('BR-001', 'Anna Nagar Main', 'Chennai'),
('BR-002', 'Indiranagar',     'Bengaluru'),
('BR-003', 'Banjara Hills',   'Hyderabad');

INSERT INTO RelationshipManagers (emp_code, full_name, branch_id) VALUES
('RM-101', 'Kavya Iyer',   1),
('RM-102', 'Rohan Verma',  2),
('RM-103', 'Sneha Reddy',  3);

INSERT INTO Customers (full_name, address, pan_number) VALUES
('Arjun Nair',   '12 Lake View Rd, Chennai',   'ABCDE1234F'),
('Meera Joshi',  '45 100ft Rd, Bengaluru',     'FGHIJ5678K'),
('Vikram Singh', '88 Jubilee Hills, Hyderabad','KLMNO9012P');

INSERT INTO Accounts (account_number, customer_id, branch_id, rm_id, account_type, balance, opened_date) VALUES
('ACCT-10001', 1, 1, 1, 'Savings',  75000.00, '2026-08-15'),
('ACCT-10002', 2, 2, 2, 'Savings', 142000.00, '2026-09-10'),
('ACCT-10003', 3, 3, 3, 'Current',  55000.00, '2026-09-25'),
('ACCT-10004', 1, 1, 1, 'Salary',   18000.00, '2026-05-01');

INSERT INTO Transactions (account_id, tx_type, amount, description) VALUES
(1, 'CREDIT', 25000.00, 'Salary deposit'),
(2, 'DEBIT',   3500.00, 'NEFT transfer');
GO

-- 2. Update and delete sample records
UPDATE Accounts
SET balance = balance + 5000.00
WHERE account_number = 'ACCT-10001';

DELETE FROM Accounts
WHERE account_number = 'ACCT-10004';
GO

-- 3. Retrieve accounts opened in the last quarter with balance above threshold using AND, OR, IN, BETWEEN
SELECT account_number, account_type, balance, opened_date
FROM Accounts
WHERE (account_type IN ('Savings', 'Current'))
  AND (opened_date BETWEEN '2026-07-01' AND '2026-09-30')
  AND (balance > 60000.00 OR account_type = 'Current');
GO

-- 4. Differentiate DROP, TRUNCATE, and DELETE on a test table (IDENTITY & Rollback)
CREATE TABLE TestAudit (
    id   INT IDENTITY(1,1) PRIMARY KEY,
    note VARCHAR(50)
);

-- (a) DELETE inside a transaction can be rolled back and does NOT reset IDENTITY
INSERT INTO TestAudit (note) VALUES ('Row 1'), ('Row 2');
BEGIN TRAN;
    DELETE FROM TestAudit WHERE id = 1;
ROLLBACK TRAN;
SELECT 'After DELETE + ROLLBACK' AS step, * FROM TestAudit;

DELETE FROM TestAudit;
INSERT INTO TestAudit (note) VALUES ('Row 3 after DELETE');
SELECT 'IDENTITY preserved after DELETE' AS step, * FROM TestAudit; -- id = 3

-- (b) TRUNCATE removes all rows, resets IDENTITY back to 1 (and in SQL Server CAN be rolled back inside BEGIN TRAN)
BEGIN TRAN;
    TRUNCATE TABLE TestAudit;
ROLLBACK TRAN;
SELECT 'After TRUNCATE + ROLLBACK' AS step, * FROM TestAudit;

TRUNCATE TABLE TestAudit;
INSERT INTO TestAudit (note) VALUES ('Row 1 after TRUNCATE');
SELECT 'IDENTITY reset to 1 after TRUNCATE' AS step, * FROM TestAudit; -- id = 1

-- (c) DROP removes the table structure and data permanently
DROP TABLE TestAudit;
GO
