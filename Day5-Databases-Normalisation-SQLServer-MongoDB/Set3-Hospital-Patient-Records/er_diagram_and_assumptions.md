# 3NF Decomposition, ER Diagram & Assumptions – Set 3 (Hospital Records)

## 1. 3NF Decomposition Steps
Original wide sheet: `(patient, address, doctor, department, visit_date, diagnosis, prescription, bill_amount, notes)`

1. **Departments**(`dept_id` PK, `dept_name`): Removes transitive dependency `doctor → department`.
2. **Patients**(`patient_id` PK, `full_name`, `address`, `phone`): Isolates patient demographics so address updates happen in one place.
3. **Doctors**(`doctor_id` PK, `full_name`, `dept_id` FK): Links each doctor to a single department.
4. **Visits**(`visit_id` PK, `patient_id` FK, `doctor_id` FK, `visit_date`, `diagnosis`, `prescription`, `notes`): Records each consultation event.
5. **Billing**(`bill_id` PK, `visit_id` FK/UQ, `bill_amount`, `bill_status`): Isolates billing status (`Open`/`Paid`) from clinical visit data.

## 2. Effect of `ALTER TABLE` Operations
- **Add `insurance_id` (`VARCHAR(40) NULL`):** Existing patient rows receive `NULL` without breaking inserts or requiring downtime.
- **Drop `CHK_Billing_Status`:** Removes the `Open/Paid/Waived` restriction, allowing new billing statuses without altering the table again.
- **Rename `Billing` → `PatientBills` (`sp_rename`):** Updates the table name in system metadata; any queries/views referencing `Billing` must be updated to `PatientBills`.

## 3. Three Assumptions Made
1. Each doctor belongs to **one primary department** (`Doctors.dept_id`).
2. Each visit generates **at most one billing record** (`Billing.visit_id` is `UNIQUE`).
3. Patients may be **self-pay** (no insurance), so `insurance_id` is nullable.

## 4. ER Diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ DOCTORS : has
    PATIENTS    ||--o{ VISITS  : attends
    DOCTORS     ||--o{ VISITS  : conducts
    VISITS      ||--o| BILLING : generates
```
