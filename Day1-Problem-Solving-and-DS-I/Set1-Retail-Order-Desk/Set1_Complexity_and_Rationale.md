# Set 1 – Retail Order Desk

**Source Code:** [set1_retail_order_desk.py](./set1_retail_order_desk.py)  
**Dataset:** [orders.csv](./orders.csv) (50,000 records)

---

## Task 1: Linear Search vs. Binary Search (50,000 Orders)

- **Linear Search:** Checks orders one by one (`O(n)` time, `O(1)` space).
- **Binary Search:** Halves the sorted `orderId` list each step (`O(log n)` time, `O(1)` space).
- **Observed Result:** For 501 lookups, Linear Search took **92.437 ms** while Binary Search took **0.399 ms** (**231.5x faster**), because Binary Search inspects at most ~16 records instead of scanning up to 50,000.

---

## Task 2: Sorting 10,000 Orders by Amount (Descending)

| Algorithm | Time Complexity | Space | Observed Time (10,000 rows) |
|---|---|---|---|
| Selection Sort | O(n²) | O(1) | **813.86 ms** |
| Merge Sort | O(n log n) | O(n) | **8.17 ms** |
| Built-in `sorted()` (Timsort) | O(n log n) | O(n) | **0.91 ms** |

### First Three Passes Trace (Selection Sort, Descending)
Sample amounts: `[120.0, 450.5, 89.0, 999.0, 310.0]`

1. **Pass 1:** Max in `0..4` is `999.0` (index 3) → swap index 0 & 3:  
   `[999.0, 450.5, 89.0, 120.0, 310.0]`
2. **Pass 2:** Max in `1..4` is `450.5` (index 1) → no swap:  
   `[999.0, 450.5, 89.0, 120.0, 310.0]`
3. **Pass 3:** Max in `2..4` is `310.0` (index 4) → swap index 2 & 4:  
   `[999.0, 450.5, 310.0, 120.0, 89.0]`

---

## Task 3: Duplicate Order Detection (Hash Map)

- **Structure Used:** Python `dict` keyed by `(customerId, amount, minute_bucket)` where `minute_bucket` is `YYYY-MM-DD HH:MM`.
- **Complexity:** **O(n)** average time, **O(n)** space.
- **Rationale:** Each order is checked in O(1) average time instead of an O(n²) pairwise scan.

---

## Task 4: Custom Stack & Queue vs. Built-Ins

- **Undo Last Edit (Stack - LIFO):** `CustomStack` (`O(1)` push/pop) vs. built-in `list` (`append`/`pop`).
- **Dispatch Line (Queue - FIFO):** Linked-list `CustomQueue` (`O(1)` enqueue/dequeue) vs. `collections.deque` (`append`/`popleft`).
- **Rationale:** Using a linked-list queue or `deque` avoids the O(n) shift cost of `list.pop(0)`.

---

## Task 5: Refund Change (Greedy vs. Dynamic Programming)

- **Standard INR `[1, 2, 5, 10, 20, 50, 100, 500]` for 386:** Greedy finds the optimal **8** notes/coins (`[100, 100, 100, 50, 20, 10, 5, 1]`).
- **Where Greedy Fails:** Denominations `[1, 3, 4]` for amount `6`:
  - **Greedy:** Picks `4`, then `1`, `1` → **3 coins** (`[4, 1, 1]`, suboptimal).
  - **Dynamic Programming:** Evaluates all subproblems (`O(amount × k)` time, `O(amount)` space) → **2 coins** (`[3, 3]`, optimal).

---

## Console Output

```text
=== Task 1: Linear Search vs Binary Search (50,000 orders) ===
Sample lookup Order 121223 -> Order(order_id=121223, customer_id=5507, amount=1618.55, created_at='2026-10-14 18:42:33')
501 lookups | Linear Search: 92.437 ms | Binary Search: 0.399 ms
Speedup: 231.5x faster with Binary Search

=== Task 2: Sorting 10,000 Orders by Amount (Descending) ===
Selection Sort O(n^2):     813.86 ms
Merge Sort O(n log n):     8.17 ms
Built-in Timsort (C):      0.91 ms
Top 3 amounts: [2499.89, 2498.93, 2498.6]

=== Task 3: Duplicate Order Detection (Hash Map) ===
Total orders scanned: 50000 | Duplicate pairs flagged: 4
  Duplicate -> Customer 5002, Amount 499.99: Order 100250 (2026-10-14 09:15:10) & Order 100251 (2026-10-14 09:15:42)
  Duplicate -> Customer 5003, Amount 499.99: Order 101250 (2026-10-14 09:15:10) & Order 101251 (2026-10-14 09:15:42)
  Duplicate -> Customer 5002, Amount 499.99: Order 100250 (2026-10-14 09:15:10) & Order 125000 (2026-10-14 09:15:10)
  Duplicate -> Customer 5002, Amount 499.99: Order 100250 (2026-10-14 09:15:10) & Order 125001 (2026-10-14 09:15:42)

=== Task 4: Custom Stack & Queue vs Built-ins ===
CustomStack undo -> Edit #2: Apply promo SAVE10
Built-in list undo -> Edit #2: Apply promo SAVE10
CustomQueue dispatch -> 100001, 100002
Built-in deque dispatch -> 100001, 100002

=== Task 5: Refund Change (Greedy vs Dynamic Programming) ===
Standard INR (386): Greedy uses 8 notes/coins -> [100, 100, 100, 50, 20, 10, 5, 1]
Non-canonical [1, 3, 4] for amount 6:
  Greedy gives 3 coins -> [4, 1, 1] (suboptimal)
  DP gives     2 coins -> [3, 3] (optimal)
```
