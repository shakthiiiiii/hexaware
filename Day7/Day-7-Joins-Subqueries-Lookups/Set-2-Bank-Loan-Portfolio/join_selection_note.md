# Set 2 – Join and Subquery Selection Note
**Project:** Bank Loan Portfolio (`BankLoanDB` / `BankLoanMongoDB`)

---

## 1. Join Type Chosen for Each Business Question

| Q# | Business Question | Join Type Selected | Why This Join Was Chosen |
|----|-------------------|--------------------|--------------------------|
| Q1 | Loans with customer names | `INNER JOIN` | Every loan belongs to an existing customer. |
| Q2 | Loans with branch names | `INNER JOIN` | Every loan is issued by one branch. |
| Q3 | Loans overdue > 3 instalments | `INNER JOIN` | Only matching loan–customer–branch records are needed, filtered by `OverdueInstalments > 3`. |
| Q4 | Customers with loans in > 1 branch | `INNER JOIN` + `GROUP BY` | Counts distinct `BranchID` values per customer; `HAVING COUNT(DISTINCT l.BranchID) > 1` filters the result. |
| Q5 | Guarantors who are also borrowers | `SELF JOIN` | `Loans` is joined twice (`l1` for the guaranteed loan and `l2` for the guarantor's own loan) to detect borrowers acting as guarantors. |
| Q6 | Branches with no loans | `LEFT JOIN` | Keeps all branches; `WHERE l.LoanID IS NULL` identifies branches 4 and 5 with no loans. |
| Q7 | Loans and their repayments | `LEFT JOIN` | Keeps every loan, including Loan 5007 which has no repayments yet. |
| Q8 | Customers and total loan amount | `INNER JOIN` + `GROUP BY` | Sums loan amounts for every customer who holds at least one loan. |
| Q9 | Loans without repayments | `LEFT JOIN` | Keeps all loans and filters `WHERE r.RepaymentID IS NULL`. |
| Q10 | Customers, loans, and guarantor details | `INNER JOIN` + `LEFT JOIN`s | Every loan has a customer (`INNER JOIN`), while some loans may not have a guarantor (`LEFT JOIN`). |

---

## 2. Why Each Join Type Was Selected

- **INNER JOIN:** Used when records must exist on both sides (loans must have a customer and a branch).
- **LEFT JOIN:** Used whenever missing child rows matter (branches without loans, loans without repayments, loans without guarantors).
- **SELF JOIN:** Used in Q5 because we compare two different loan rows inside the same `Loans` table—one guaranteed loan and the guarantor's own loan.

---

## 3. Correlated, Uncorrelated, EXISTS, NOT EXISTS, and Nested Subqueries

- **Correlated subquery (Subqueries 1 & 4):** The inner query refers to a column from the outer query (such as `l1.BranchID` or `c.CustomerID`). It runs once per outer row so each loan or customer is compared against its own branch average.
- **Uncorrelated subquery (Subquery 5):** The inner query computes the bank-wide average loan amount independently. It runs only once.
- **EXISTS (Subquery 2):** Clean yes/no check for customers who have at least one loan without duplicating customer rows.
- **NOT EXISTS (Subquery 3):** Safe way to find customers with a loan who made zero repayments in the last 60 days. Unlike `NOT IN`, it is not affected by `NULL` values.
- **Nested subquery:** Groups loans by branch inside a derived table to get each branch's maximum loan, computes the bank-wide average of those maximums, and returns branches exceeding it.

### Where a JOIN Can Replace a Subquery
- **EXISTS ("customers with at least one loan")** can be rewritten as `INNER JOIN Loans` with `DISTINCT`.
- **Subquery 5 (overall average)** still usually stays a subquery (or variable) because `AVG(LoanAmount)` cannot be placed directly in a `WHERE` clause.

---

## 4. MongoDB `$lookup` vs Embedding

- **Why `$lookup` was used:** `loans`, `customers`, and `repayments` are separate collections mirroring the SQL database. Using `$lookup` with a sub-pipeline (`$sort` + `$limit`) makes finding the latest repayment per loan very clean.
- **When embedding is better than `$lookup`:**
  - Small, fixed-size data that is almost always loaded with the loan (for example, 1–2 guarantor names stored directly on a loan document).
- **When `$lookup` (referencing) is better:**
  - Unbounded lists like monthly repayments that grow over many years (a 20-year home loan has 240+ repayments).
  - Shared master records like `customers` and `branches`, so profile updates only happen once.
