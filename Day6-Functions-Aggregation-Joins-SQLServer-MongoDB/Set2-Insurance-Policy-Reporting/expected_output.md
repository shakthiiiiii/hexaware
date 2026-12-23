# Expected Output & WHERE vs. HAVING – Set 2 (Insurance Policy Reporting)

## 1. `WHERE` vs. `HAVING` (Using Query Q3)
In **Q3** (`Customers with more than one active policy`):
- **`WHERE p.status = 'Active'`** filters **individual rows before grouping**, so expired policies (`POL-2024-5501`) are excluded from the count.
- **`HAVING COUNT(p.policy_id) > 1`** filters **grouped aggregates after `GROUP BY`**, keeping only customers who have 2 or more active policies.

## 2. Expected SQL Query Outputs (`reports.sql`)
- **Q1 (Expiring in 30 days from `2026-10-14`):** `101` (`XXXX-XXXX-8812`, Motor, `2026-10-25`), `103` (`XXXX-XXXX-3321`, Life, `2026-11-01`).
- **Q2 (Premium per product):** `Health` → `40000.00`, `Life` → `35000.00`, `Motor` → `27000.00`.
- **Q3 (Customers with >1 active policy):** `1` (`Rajesh Kumar`, `2`), `2` (`Sneha Patel`, `2`).
- **Q4 (Claim ratio per product):** `Health`: `37.50%` (`15000 / 40000`), `Motor`: `29.63%` (`8000 / 27000`), `Life`: `0.00%`.
- **Q5 (Policies without claims):** `103` (`XXXX-XXXX-3321`), `105` (`XXXX-XXXX-1190`), `106` (`XXXX-XXXX-5501`).
- **Q6 (Average premium by age band):** `Under 30` → `15000.00`, `30-50` → `23500.00`, `Above 50` → `12500.00`.
- **Q7 (Monthly new policies):** `2024-05`: `1`, `2025-10`: `1`, `2025-11`: `1`, `2026-08`: `1`, `2026-09`: `2`.
- **Q8 (Top-5 agents by premium):** `12 Suresh Rao` (`25000`), `13 Pooja Nair` (`22000`), `11 Neha Gupta` (`18000`), `14 Rohan Mehta` (`15000`), `10 Amit Shah` (`12000`).

## 3. Expected MongoDB Pipeline Outputs (`reports.js`)
- **Pipeline 1 (Claims per status):** `Settled` → `3`, `Under Review` → `1`, `Rejected` → `1`.
- **Pipeline 2 (Avg settlement days):** `(4 + 6 + 2) / 3` = **`4.0` days**.
- **Pipeline 3 (Top 3 damage categories):** `Hospitalization` (`2`), `Bumper` (`1`), `Water Damage` (`1`).
