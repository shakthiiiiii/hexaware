-- Day5 | Shakthi | Adapted practice assignment
-- Day 5 - Set 3: Seed Data, ALTER TABLE & WHERE/LIKE Queries (SQL Server 2025)

USE HospitalRecordsDB;
GO

-- 1. Insert sample records
INSERT INTO Departments (dept_name) VALUES
('Cardiology'), ('Orthopedics'), ('Pediatrics');

INSERT INTO Patients (full_name, address, phone) VALUES
('Ananya Rao',   '14 Gandhi St, Chennai',   '9123456701'),
('Karthik Menon','22 MG Road, Bengaluru',   '9123456702'),
('Divya Sharma', '7 Park Ave, Hyderabad',   '9123456703');

INSERT INTO Doctors (full_name, dept_id) VALUES
('Dr. Arvind Nair',  1),
('Dr. Neha Kapoor',  1),
('Dr. Suresh Babu',  2),
('Dr. Priya Das',    3);

INSERT INTO Visits (patient_id, doctor_id, visit_date, diagnosis, prescription, notes) VALUES
(1, 1, '2026-10-05', 'Mild Hypertension', 'Amlodipine 5mg', 'Follow-up in 30 days'),
(2, 3, '2026-10-12', 'Knee Sprain',       'Ibuprofen 400mg', 'Rest and physiotherapy'),
(3, 4, '2026-09-20', 'Seasonal Flu',      'Paracetamol',     'Hydration advised');

INSERT INTO Billing (visit_id, bill_amount) VALUES
(1, 1500.00),  -- defaults bill_status to 'Open'
(2, 2200.00),
(3,  650.00);
GO

-- 2. Update and delete sample data
UPDATE Billing
SET bill_status = 'Paid'
WHERE visit_id = 1;

DELETE FROM Visits
WHERE visit_id = 3;  -- ON DELETE CASCADE removes Billing row for visit_id = 3
GO

-- 3. Retrieve patients visited in October 2026 and doctors of a department using WHERE and LIKE
SELECT p.patient_id, p.full_name, v.visit_date, v.diagnosis
FROM Patients p
JOIN Visits v ON p.patient_id = v.patient_id
WHERE v.visit_date BETWEEN '2026-10-01' AND '2026-10-31';

SELECT d.doctor_id, d.full_name, dep.dept_name
FROM Doctors d
JOIN Departments dep ON d.dept_id = dep.dept_id
WHERE dep.dept_name LIKE 'Cardio%';
GO

-- 4. ALTER TABLE operations: add column, rename table, drop constraint
-- (a) Add 'insurance_id' column to Patients (allows NULL for self-pay patients)
ALTER TABLE Patients
ADD insurance_id VARCHAR(40) NULL;

-- (b) Drop the status CHECK constraint on Billing so custom statuses can be added if needed
ALTER TABLE Billing
DROP CONSTRAINT CHK_Billing_Status;

-- (c) Rename Billing table to PatientBills
EXEC sp_rename 'Billing', 'PatientBills';

SELECT * FROM Patients;
SELECT * FROM PatientBills;
GO
