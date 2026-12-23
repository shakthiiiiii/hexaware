# Set 1 – Join and Subquery Selection Note
**Project:** Logistics Shipment Analysis (`LogisticsDB` / `LogisticsMongoDB`)

---

## 1. Join Type Chosen for Each Business Question

| Q# | Business Question | Join Type Selected | Why This Join Was Chosen |
|----|-------------------|--------------------|--------------------------|
| Q1 | Shipments with customer names | `INNER JOIN` | Every shipment belongs to a valid customer. We only want matching rows. |
| Q2 | Shipments with carrier names | `INNER JOIN` | Every shipment uses one carrier. We only need shipments paired with their carrier. |
| Q3 | Shipments delayed > 2 days with carrier names | `INNER JOIN` | Only matching shipment–carrier pairs are needed, filtered by `DelayDays > 2`. |
| Q4 | Shipments with source and destination hub names | Two `INNER JOIN`s | The `Hubs` table is joined twice with aliases `sh` (source) and `dh` (destination). |
| Q5 | Hubs with no outbound shipments | `LEFT JOIN` | Keeps all hubs and matches outbound shipments; `WHERE s.ShipmentID IS NULL` finds hubs without any. |
| Q6 | All customers and their shipments | `LEFT JOIN` | Keeps customers 105 and 106 even though they have no shipments. |
| Q7 | All shipments and delivery events | `LEFT JOIN` | Shows every shipment, including pending ones (1011, 1012) that have no events yet. |
| Q8 | Employees with their supervisors | `SELF JOIN` (`LEFT JOIN`) | `Employees` references itself via `SupervisorID`. Using `LEFT JOIN` keeps the top director (`NULL` supervisor). |
| Q9 | Shipments with no delivery events | `LEFT JOIN` | Keeps all shipments and filters `WHERE de.EventID IS NULL` to find shipments with no tracking events. |
| Q10 | All hubs and outbound shipments | `FULL OUTER JOIN` | Returns all hubs and all shipments even when a hub has no outbound shipment. |

---

## 2. Why Each Join Type Was Selected

- **INNER JOIN:** Used when every record must have a match on both sides (for example, every shipment has a customer, carrier, source hub, and destination hub).
- **LEFT JOIN:** Used when we must keep all rows from the left table even when no matching row exists on the right (finding hubs with no outbound shipments, customers with no shipments, or shipments without events).
- **FULL OUTER JOIN:** Used in Q10 to show unmatched records from both tables (`Hubs` and `Shipments`) in a single result set.
- **SELF JOIN:** Used in Q8 because both employees and supervisors are stored inside the same `Employees` table.

---

## 3. Why EXISTS, Subqueries, and Rewrites Were Used

- **IN:** Good when checking if a column matches a simple list of values from an inner query (customers shipping to hubs 4 or 5).
- **EXISTS:** Good for yes/no checks ("does this customer have at least one shipment?"). It stops scanning once the first match is found and avoids duplicate rows.
- **ANY / ALL:** Used to compare a carrier's delay value against a set of shipment delays (`> ANY` means greater than at least one; `> ALL` means greater than every single delay).
- **Subquery for division ("every hub"):** Counting distinct destination hubs per customer and comparing to `COUNT(*)` from `Hubs` is simple and easy for beginners to follow.
- **Subquery with AVG:** Compares each carrier's average delay with the overall average delay calculated across all shipments.
- **Nested subquery:** Used to find the second-highest shipping cost per hub by excluding the maximum cost and taking the next highest cost.

### Where a JOIN Can Replace a Subquery
- **IN -> INNER JOIN + DISTINCT:** Readable when you also want to show columns from `Shipments`. `IN` is often easier to read when you only need columns from `Customers`.
- **EXISTS -> INNER JOIN + DISTINCT:** Both give the same customers who have shipments. `EXISTS` is cleaner when you only need a yes/no check because it avoids duplicate rows automatically.

---

## 4. MongoDB `$lookup` vs Embedding

- **Why `$lookup` was used:** `shipments`, `deliveryEvents`, `customers`, and `carriers` are stored in separate normalized collections matching our SQL Server schema. `$lookup` joins them at query time just like a SQL `LEFT JOIN`.
- **When embedding is better than `$lookup`:**
  - When child records are small, fixed, and almost always read together with the parent (for example, 2–5 tracking events stored inside a shipment document).
  - When you want single-query reads without join overhead.
- **When `$lookup` (referencing) is better:**
  - When data is shared across many records (e.g., customer or carrier info updated in one place).
  - When the related list could grow very large and risk exceeding MongoDB's 16 MB document size limit.
