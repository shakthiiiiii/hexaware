# Set 2 – Retail Banking Transaction Review

**Source Code:** [set2_retail_banking.py](./set2_retail_banking.py)

---

## Complexity Table & Justification

| Task | Algorithm / Structure | Best | Average | Worst | Space | Justification |
|---|---|---|---|---|---|---|
| **1. Transaction Lookup** | Binary Search (100,000 sorted IDs) | O(1) | O(log n) | O(log n) | O(1) | Max **16** comparisons vs. up to **100,000** in linear search. |
| **2a. Statement Sort (Small)** | Insertion Sort | O(n) | O(n²) | O(n²) | O(1) | Stable and fast for small or nearly-sorted statements. |
| **2b. Statement Sort (Large)** | Merge Sort | O(n log n) | O(n log n) | O(n log n) | O(n) | Guaranteed O(n log n) and stable when merging with `<=`. |
| **3. Duplicate Postings (60s)** | Hash Map (`dict` by `(account, amount, merchant)`) | O(n log n) | O(n log n) | O(n log n) | O(n) | Sorting by timestamp takes O(n log n), then O(1) average hash lookup checks the 60s window. |
| **4. Backlog & Adjustments** | Linked-List Queue & Array Stack | O(1) | O(1) | O(1) | O(n) | Implemented without `collections`; FIFO for review backlog, LIFO for reversing adjustments. |
| **5. Min & Max Amount** | Divide-and-Conquer vs. Brute-Force | O(n) | O(n) | O(n) | D&C: O(log n), BF: O(1) | D&C uses fewer comparisons (**82,766** vs. **99,998**), though a simple loop has less Python call overhead. |

---

## Why Stability Matters (Task 2)

A **stable** sort keeps equal-key items in their original order. When **Salary Credit** (`+5000.00`), **Rent Debit** (`-1200.00`), and **Utility Bill** (`-150.00`) share the timestamp `10:30:00`, both Insertion Sort and Merge Sort preserve `Salary Credit` first so the statement never shows a false negative balance.

---

## Sample Input / Output

```text
=== Task 1: Binary vs Linear Search Comparisons (100,000 IDs) ===
Binary Search comparisons -> Best: 1, Average: 15.7, Worst: 16
Linear Search comparisons -> Best: 1, Average: 45987.1, Worst: 100000

=== Task 2: Stable Sorting (Same Timestamp Preservation) ===
Insertion Sort order (tx_id, seq_order): [(102, 2), (101, 1), (103, 3), (104, 4)]
Merge Sort order     (tx_id, seq_order): [(102, 2), (101, 1), (103, 3), (104, 4)]
Notice Salary Credit (101) stays before Rent Debit (103) and Utility Bill (104) at 10:30:00.

=== Task 3: Duplicate Postings Within 60 Seconds ===
Duplicate alert: tx 201 & tx 202 (ACC-9, CoffeeShop, 5.5)

=== Task 4: Manual-Review Queue & Reverse-Adjustment Stack ===
Next to review (FIFO): TX-201 (Flagged)
Reverse last adjustment (LIFO): Adj #2: -15.00 chargeback

=== Task 5: Divide-and-Conquer Min/Max vs Brute-Force (50,000 amounts) ===
Min: 2.97, Max: 49999.13
Divide & Conquer -> 82766 comparisons (4.21 ms)
Brute-Force Scan -> 99998 comparisons (0.96 ms)
```
