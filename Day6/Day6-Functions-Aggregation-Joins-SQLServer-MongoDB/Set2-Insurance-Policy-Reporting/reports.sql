-- Day6 | Shakthi | Adapted practice assignment
-- Day 6 - Set 2: Insurance Policy Reporting (SQL Server 2025)

CREATE DATABASE InsuranceReportingDB;
GO
USE InsuranceReportingDB;
GO

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    birth_date  DATE NOT NULL
);

CREATE TABLE agents (
    agent_id   INT PRIMARY KEY,
    agent_name VARCHAR(100) NOT NULL
);

CREATE TABLE policies (
    policy_id     INT PRIMARY KEY,
    policy_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id   INT NOT NULL REFERENCES customers(customer_id),
    agent_id      INT NOT NULL REFERENCES agents(agent_id),
    product_name  VARCHAR(60) NOT NULL,
    start_date    DATE NOT NULL,
    expiry_date   DATE NOT NULL,
    status        VARCHAR(20) NOT NULL
);

CREATE TABLE premiums (
    premium_id INT PRIMARY KEY,
    policy_id  INT NOT NULL REFERENCES policies(policy_id),
    amount     DECIMAL(12,2) NOT NULL,
    paid_date  DATE NOT NULL
);

CREATE TABLE claims (
    claim_id     INT PRIMARY KEY,
    policy_id    INT NOT NULL REFERENCES policies(policy_id),
    claim_amount DECIMAL(12,2) NOT NULL,
    claim_date   DATE NOT NULL
);

INSERT INTO customers VALUES
(1, 'Rajesh Kumar', '1998-04-12'),
(2, 'Sneha Patel',  '1984-09-20'),
(3, 'Kiran Das',    '1965-02-05');

INSERT INTO agents VALUES
(10, 'Amit Shah'), (11, 'Neha Gupta'), (12, 'Suresh Rao'),
(13, 'Pooja Nair'), (14, 'Rohan Mehta'), (15, 'Deepa Iyer');

INSERT INTO policies VALUES
(101, 'POL-2025-8812', 1, 10, 'Motor',  '2025-10-20', '2026-10-25', 'Active'),
(102, 'POL-2026-4419', 1, 11, 'Health', '2026-08-15', '2027-08-15', 'Active'),
(103, 'POL-2025-3321', 2, 12, 'Life',   '2025-11-01', '2026-11-01', 'Active'),
(104, 'POL-2026-7740', 2, 13, 'Health', '2026-09-10', '2027-09-10', 'Active'),
(105, 'POL-2026-1190', 3, 14, 'Motor',  '2026-09-18', '2027-09-18', 'Active'),
(106, 'POL-2024-5501', 3, 15, 'Life',   '2024-05-01', '2026-05-01', 'Expired');

INSERT INTO premiums VALUES
(1, 101, 12000.00, '2025-10-20'),
(2, 102, 18000.00, '2026-08-15'),
(3, 103, 25000.00, '2025-11-01'),
(4, 104, 22000.00, '2026-09-10'),
(5, 105, 15000.00, '2026-09-18'),
(6, 106, 10000.00, '2024-05-01');

INSERT INTO claims VALUES
(901, 101, 8000.00,  '2026-06-12'),
(902, 102, 10000.00, '2026-09-20'),
(903, 104, 5000.00,  '2026-09-28');
GO

-- Reference date '2026-10-14' used for deterministic DATEADD/DATEDIFF results

-- Q1: Policies expiring in the next 30 days (with masked policy number)
SELECT
    policy_id,
    CONCAT('XXXX-XXXX-', RIGHT(policy_number, 4)) AS masked_policy_no,
    product_name,
    expiry_date
FROM policies
WHERE status = 'Active'
  AND expiry_date BETWEEN '2026-10-14' AND DATEADD(DAY, 30, '2026-10-14');

-- Q2: Premium collected per product
SELECT
    p.product_name,
    SUM(pr.amount) AS total_premium
FROM policies p
JOIN premiums pr ON p.policy_id = pr.policy_id
GROUP BY p.product_name
ORDER BY total_premium DESC;

-- Q3: Customers with more than one active policy
SELECT
    c.customer_id,
    c.full_name,
    COUNT(p.policy_id) AS active_policies
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
WHERE p.status = 'Active'
GROUP BY c.customer_id, c.full_name
HAVING COUNT(p.policy_id) > 1;

-- Q4: Claim ratio per product (total claims / total premium)
SELECT
    p.product_name,
    SUM(pr.amount) AS total_premium,
    ISNULL(SUM(cl.claim_amount), 0) AS total_claims,
    ROUND(ISNULL(SUM(cl.claim_amount), 0) * 100.0 / SUM(pr.amount), 2) AS claim_ratio_pct
FROM policies p
JOIN premiums pr ON p.policy_id = pr.policy_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
GROUP BY p.product_name;

-- Q5: Policies without claims
SELECT
    p.policy_id,
    CONCAT('XXXX-XXXX-', RIGHT(p.policy_number, 4)) AS masked_policy_no,
    p.product_name
FROM policies p
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL;

-- Q6: Average premium by customer age band (CASE + DATEDIFF)
SELECT
    CASE
        WHEN DATEDIFF(YEAR, c.birth_date, '2026-10-14') < 30 THEN 'Under 30'
        WHEN DATEDIFF(YEAR, c.birth_date, '2026-10-14') BETWEEN 30 AND 50 THEN '30-50'
        ELSE 'Above 50'
    END AS age_band,
    ROUND(AVG(pr.amount), 2) AS avg_premium
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
JOIN premiums pr ON p.policy_id = pr.policy_id
GROUP BY
    CASE
        WHEN DATEDIFF(YEAR, c.birth_date, '2026-10-14') < 30 THEN 'Under 30'
        WHEN DATEDIFF(YEAR, c.birth_date, '2026-10-14') BETWEEN 30 AND 50 THEN '30-50'
        ELSE 'Above 50'
    END;

-- Q7: Monthly new policies
SELECT
    FORMAT(start_date, 'yyyy-MM') AS start_month,
    COUNT(*) AS new_policies
FROM policies
GROUP BY FORMAT(start_date, 'yyyy-MM')
ORDER BY start_month;

-- Q8: Top-5 agents by premium (plus policy age band)
SELECT TOP 5
    a.agent_id,
    a.agent_name,
    SUM(pr.amount) AS total_premium
FROM agents a
JOIN policies p ON a.agent_id = p.agent_id
JOIN premiums pr ON p.policy_id = pr.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC;

-- Policy age bands using DATEDIFF and CASE
SELECT
    CONCAT('XXXX-XXXX-', RIGHT(policy_number, 4)) AS masked_policy_no,
    DATEDIFF(DAY, start_date, '2026-10-14') AS policy_age_days,
    CASE
        WHEN DATEDIFF(DAY, start_date, '2026-10-14') < 90  THEN 'New (<90d)'
        WHEN DATEDIFF(DAY, start_date, '2026-10-14') < 365 THEN 'Mid-Term (90-364d)'
        ELSE 'Seasoned (1yr+)'
    END AS policy_age_band
FROM policies;
GO
