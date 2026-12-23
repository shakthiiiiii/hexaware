# Set 3 – Join and Subquery Selection Note
**Project:** Retail Returns and Refunds (`RetailReturnsDB` / `RetailReturnsMongoDB`)

---

## 1. Join Type Chosen for Each Business Question

| Q# | Business Question | Join Type Selected | Why This Join Was Chosen |
|----|-------------------|--------------------|--------------------------|
| Q1 | Returns with customer names | `INNER JOIN` | Every return is linked to a valid customer. |
| Q2 | Returned products with product names | `INNER JOIN` | Every return refers to one existing product. |
| Q3 | Products with return rate > 10% | `INNER JOIN` + `LEFT JOIN` (on aggregated subqueries) | Aggregating sales and returns separately avoids duplicate multiplication. `LEFT JOIN` handles products with zero returns safely. |
| Q4 | Customers with returns but no refunds | `INNER JOIN` + `LEFT JOIN` | Must have a return (`INNER JOIN`), and `WHERE rf.RefundID IS NULL` finds returns without a refund (`LEFT JOIN`). |
| Q5 | Stores with highest refund value | `INNER JOIN` + `GROUP BY` + subquery | Totals refunds per store and filters those matching the maximum store total. |
| Q6 | Employees with their managers | `SELF JOIN` (`LEFT JOIN`) | Employees and managers live in the same `Employees` table; `LEFT JOIN` keeps the top manager (`ManagerID IS NULL`). |
| Q7 | Returns and refund details | `LEFT JOIN` | Shows all returns, including Returns 4 and 7 that have not been refunded yet. |
| Q8 | Customers and their return details | `LEFT JOIN` | Keeps all customers, including Customer 307 who has no returns. |
| Q9 | Products without any returns | `LEFT JOIN` | Keeps all products; `WHERE rt.ReturnID IS NULL` returns Product 6 (Water Bottle). |
| Q10 | Stores and total refund values | `LEFT JOIN` + `GROUP BY` | Ensures every store appears even if it had zero refunds. |

---

## 2. Why IN, NOT IN, NULL Demonstration, and NOT EXISTS Were Used

- **IN:** Simple, readable way to match customers who appear in the non-NULL feedback list.
- **NOT IN (NULL pitfall):** Demonstrated intentionally on `ReturnFeedback.SubmittedByCustomerID`, which contains a `NULL` row (`FeedbackID = 4`). Because comparing anything to `NULL` evaluates to `UNKNOWN`, `NOT IN` without filtering `IS NOT NULL` returns **0 rows**!
- **NOT EXISTS (recommended fix):** Evaluates row-by-row existence cleanly, ignores `NULL` values automatically, and accurately returns customers `305`, `306`, and `307`.

---

## 3. Why ANY, ALL, and Nested Subqueries Were Used

- **ANY:** Finds stores whose total refund is higher than **at least one** other store in the same region.
- **ALL:** Finds stores whose total refund is higher than **every** other store in the same region (i.e. the top-refund store in North and West).
- **Nested subquery 1:** Compares each product's total refund against the average total refund across all refunded products.
- **Nested subquery 2:** Compares each customer's total refund against the average single refund amount in the North region.

### Where a JOIN Can Replace a Subquery
- **IN (customers who gave feedback)** can be rewritten as `INNER JOIN ReturnFeedback` with `DISTINCT`.
- **Subquery Q9 (products without returns)** is already solved cleanly using `LEFT JOIN ... WHERE rt.ReturnID IS NULL`, which is often more readable than `NOT IN`.

---

## 4. SQL Server JOINs vs MongoDB `$lookup`

| Feature | SQL Server JOIN | MongoDB `$lookup` |
|---------|-----------------|-------------------|
| Output format | Flat tabular rows | Nested array inside each document |
| Default behavior | Depends on type (`INNER`, `LEFT`, `FULL`) | Always acts like `LEFT OUTER JOIN` |
| Turning into INNER JOIN | Use `INNER JOIN` keyword | Add `$unwind` after `$lookup` |
| Foreign key enforcement | Strict (enforced by database) | Not enforced automatically |

### When Embedding Is Better Than `$lookup`
- When feedback notes or small status arrays are small and always fetched with the return document, embedding them directly inside `returns` reduces extra `$lookup` calls and keeps reads fast.
- Keep `customers`, `products`, and `stores` in separate collections when they are shared across many transactions and updated independently.
