# Expected Output & NULL Effect – Set 3 (Telecom Usage & Billing)

## 1. Expected SQL Query Outputs (`reports.sql`)
- **Q1 (Total call minutes per plan):** `Unlimited 799` → `500`, `Smart 499` → `420`, `Basic 299` → `210`.
- **Q2 (Subscribers exceeding data limit):** `101 Aarav Menon` (`6.50 / 5.00 GB`), `104 Pooja Hegde` (`16.50 / 15.00 GB`).
- **Q3 (Month-wise revenue):** `2026-08` → `299.00`, `2026-09` → `2196.00`.
- **Q4 (Invoices overdue > 15 days vs `2026-10-14`):** `INV-202609-5001` (`29` days, `Overdue (>15d)`), `INV-202609-5004` (`24` days, `Overdue (>15d)`).
- **Q5 (Subscribers with no usage):** `105 Karan Malhotra` (`Mumbai`).
- **Q6 (ARPU by circle):** `Bengaluru` → `674.00`, `Chennai` → `424.00`, `Mumbai` → `299.00`.
- **Q7 (Plan popularity):** `Basic 299` → `2`, `Smart 499` → `2`, `Unlimited 799` → `1`.
- **Q8 (Top data consumers):** `103 Rahul Verma` (`32.00`), `104 Pooja Hegde` (`16.50`), `102 Divya Nair` (`8.00`), `101 Aarav Menon` (`6.50`), `105 Karan Malhotra` (`0.00`).

## 2. Effect of `NULL` on `SUM` and `AVG`
When `subscribers` is `LEFT JOIN`ed to `call_records`, subscriber `105` (`Karan Malhotra`) produces 1 row with `call_min = NULL` (6 total joined rows, 5 non-NULL):
- `SUM(cr.call_min)` ignores `NULL` → `1130`.
- `AVG(cr.call_min)` divides only by the **5** non-NULL rows → `1130 / 5 = 226.0`, whereas `AVG(ISNULL(cr.call_min, 0))` divides by all **6** rows → `1130 / 6 = 188.33`.

## 3. Expected MongoDB Pipeline Outputs (`reports.js`)
- **Pipeline 1 (Hourly usage):** `2026-09-10 10:00` → `370 MB` (`2` events), `2026-09-10 11:00` → `1110 MB` (`2` events).
- **Pipeline 2 (Avg session length):** `(180 + 300 + 600 + 240) / 4` = **`330` seconds**.
- **Pipeline 3 (Busiest cell tower):** `TWR-MAA-01` (`3` events, `680 MB`).
