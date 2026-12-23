-- Day5 | Shakthi | Adapted practice assignment
-- Day 5 - Set 3: Hospital Patient Records Schema (SQL Server 2025)

CREATE DATABASE HospitalRecordsDB;
GO

USE HospitalRecordsDB;
GO

CREATE TABLE Departments (
    dept_id   INT IDENTITY(1,1) PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Patients (
    patient_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name  VARCHAR(120) NOT NULL,
    address    VARCHAR(250) NOT NULL,
    phone      VARCHAR(20)  NOT NULL UNIQUE
);

CREATE TABLE Doctors (
    doctor_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    dept_id   INT          NOT NULL,
    CONSTRAINT FK_Doctors_Dept FOREIGN KEY (dept_id)
        REFERENCES Departments(dept_id) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE Visits (
    visit_id     INT IDENTITY(1,1) PRIMARY KEY,
    patient_id   INT          NOT NULL,
    doctor_id    INT          NOT NULL,
    visit_date   DATE         NOT NULL,
    diagnosis    VARCHAR(200) NOT NULL,
    prescription VARCHAR(300) NULL,
    notes        VARCHAR(500) NULL,
    CONSTRAINT CHK_Visits_ValidDate CHECK (visit_date >= '2000-01-01' AND visit_date <= CAST(GETDATE() AS DATE)),
    CONSTRAINT FK_Visits_Patient FOREIGN KEY (patient_id)
        REFERENCES Patients(patient_id) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Visits_Doctor FOREIGN KEY (doctor_id)
        REFERENCES Doctors(doctor_id) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE Billing (
    bill_id     INT IDENTITY(1,1) PRIMARY KEY,
    visit_id    INT            NOT NULL UNIQUE,
    bill_amount DECIMAL(12, 2) NOT NULL,
    bill_status VARCHAR(20)    NOT NULL CONSTRAINT DF_Billing_Status DEFAULT ('Open'),
    CONSTRAINT CHK_Billing_NonNegative CHECK (bill_amount >= 0),
    CONSTRAINT CHK_Billing_Status CHECK (bill_status IN ('Open', 'Paid', 'Waived')),
    CONSTRAINT FK_Billing_Visit FOREIGN KEY (visit_id)
        REFERENCES Visits(visit_id) ON UPDATE CASCADE ON DELETE CASCADE
);
GO
