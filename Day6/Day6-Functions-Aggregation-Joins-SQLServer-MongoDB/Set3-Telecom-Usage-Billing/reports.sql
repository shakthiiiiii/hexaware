-- Day6 | Shakthi | Adapted practice assignment
-- Day 6 - Set 3: Telecom Usage and Billing Reporting (SQL Server 2025)

CREATE DATABASE TelecomReportingDB;
GO
USE TelecomReportingDB;
GO

CREATE TABLE plans (
    plan_id       INT PRIMARY KEY,
    plan_name     VARCHAR(60) NOT NULL,
    monthly_fee   DECIMAL(10,2) NOT NULL,
    data_limit_gb DECIMAL(6,2)  NOT NULL
);

CREATE TABLE subscribers (
    sub_id    INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    circle    VARCHAR(40)  NOT NULL,
    plan_id   INT NOT NULL REFERENCES plans(plan_id)
);

CREATE TABLE call_records (
    call_id  INT PRIMARY KEY,
    sub_id   INT NOT NULL REFERENCES subscribers(sub_id),
    call_min INT NOT NULL,
    data_gb  DECIMAL(6,2) NOT NULL,
    call_dt  DATE NOT NULL
);

CREATE TABLE invoices (
    invoice_id   INT PRIMARY KEY,
    sub_id       INT NOT NULL REFERENCES subscribers(sub_id),
    invoice_date DATE NOT NULL,
    due_date     DATE NOT NULL,
    amount       DECIMAL(10,2) NOT NULL,
    paid_status  VARCHAR(15) NOT NULL -- 'Paid' or 'Unpaid'
);

INSERT INTO plans VALUES
(1, 'Basic 299',    299.00,  5.00),
(2, 'Smart 499',    499.00, 15.00),
(3, 'Unlimited 799',799.00, 50.00);

INSERT INTO subscribers VALUES
(101, 'Aarav Menon',  'Chennai',   1),
(102, 'Divya Nair',   'Chennai',   2),
(103, 'Rahul Verma',  'Bengaluru', 3),
(104, 'Pooja Hegde',  'Bengaluru', 2),
(105, 'Karan Malhotra','Mumbai',   1); -- no usage rows

INSERT INTO call_records VALUES
(1, 101, 120, 4.00, '2026-09-10'),
(2, 101,  90, 2.50, '2026-09-18'), -- total 6.50 GB > 5.00 GB limit
(3, 102, 240, 8.00, '2026-09-15'),
(4, 103, 500, 32.00,'2026-09-20'),
(5, 104, 180, 16.50,'2026-09-25'); -- total 16.50 GB > 15.00 GB limit

INSERT INTO invoices VALUES
(5001, 101, '2026-09-01', '2026-09-15', 349.00, 'Unpaid'), -- overdue > 15 days vs '2026-10-14'
(5002, 102, '2026-09-01', '2026-09-15', 499.00, 'Paid'),
(5003, 103, '2026-09-01', '2026-10-05', 799.00, 'Paid'),
(5004, 104, '2026-09-01', '2026-09-20', 549.00, 'Unpaid'), -- overdue > 15 days vs '2026-10-14'
(5005, 105, '2026-08-01', '2026-08-15', 299.00, 'Paid');
GO

-- Q1: Total call minutes per plan
SELECT
    pl.plan_name,
    ISNULL(SUM(cr.call_min), 0) AS total_call_minutes
FROM plans pl
LEFT JOIN subscribers s ON pl.plan_id = s.plan_id
LEFT JOIN call_records cr ON s.sub_id = cr.sub_id
GROUP BY pl.plan_name;

-- Q2: Subscribers exceeding their data limit
SELECT
    s.sub_id,
    s.full_name,
    pl.data_limit_gb,
    SUM(cr.data_gb) AS used_gb
FROM subscribers s
JOIN plans pl ON s.plan_id = pl.plan_id
JOIN call_records cr ON s.sub_id = cr.sub_id
GROUP BY s.sub_id, s.full_name, pl.data_limit_gb
HAVING SUM(cr.data_gb) > pl.data_limit_gb;

-- Q3: Month-wise revenue
SELECT
    FORMAT(invoice_date, 'yyyy-MM') AS billing_month,
    SUM(amount) AS total_billed
FROM invoices
GROUP BY FORMAT(invoice_date, 'yyyy-MM')
ORDER BY billing_month;

-- Q4: Invoices overdue by more than 15 days (formatted invoice no + due-date status)
SELECT
    CONCAT('INV-', FORMAT(invoice_date, 'yyyyMM'), '-', RIGHT('0000' + CAST(invoice_id AS VARCHAR(10)), 4)) AS formatted_invoice_no,
    sub_id,
    due_date,
    DATEDIFF(DAY, due_date, '2026-10-14') AS days_overdue,
    CASE
        WHEN paid_status = 'Paid' THEN 'Settled'
        WHEN DATEDIFF(DAY, due_date, '2026-10-14') > 15 THEN 'Overdue (>15d)'
        ELSE 'Pending'
    END AS due_status
FROM invoices
WHERE paid_status = 'Unpaid'
  AND DATEDIFF(DAY, due_date, '2026-10-14') > 15;

-- Q5: Subscribers with no usage
SELECT
    s.sub_id,
    s.full_name,
    s.circle
FROM subscribers s
LEFT JOIN call_records cr ON s.sub_id = cr.sub_id
WHERE cr.call_id IS NULL;

-- Q6: Average revenue per user (ARPU) by circle
SELECT
    s.circle,
    ROUND(SUM(i.amount) * 1.0 / COUNT(DISTINCT s.sub_id), 2) AS arpu
FROM subscribers s
JOIN invoices i ON s.sub_id = i.sub_id
GROUP BY s.circle;

-- Q7: Plan popularity (subscriber count per plan)
SELECT
    pl.plan_name,
    COUNT(s.sub_id) AS subscriber_count
FROM plans pl
LEFT JOIN subscribers s ON pl.plan_id = s.plan_id
GROUP BY pl.plan_name
ORDER BY subscriber_count DESC;

-- Q8: Top-10 data consumers
SELECT TOP 10
    s.sub_id,
    s.full_name,
    ISNULL(SUM(cr.data_gb), 0) AS total_data_gb
FROM subscribers s
LEFT JOIN call_records cr ON s.sub_id = cr.sub_id
GROUP BY s.sub_id, s.full_name
ORDER BY total_data_gb DESC;

-- Task 3: Effect of NULL on SUM and AVG with missing usage rows
SELECT
    COUNT(*)                         AS total_sub_usage_rows,
    COUNT(cr.call_min)               AS non_null_usage_rows,
    SUM(cr.call_min)                 AS sum_ignores_nulls,
    AVG(CAST(cr.call_min AS FLOAT))  AS avg_over_non_null_rows,
    AVG(CAST(ISNULL(cr.call_min, 0) AS FLOAT)) AS avg_including_zero_usage
FROM subscribers s
LEFT JOIN call_records cr ON s.sub_id = cr.sub_id;
GO
