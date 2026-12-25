# Set 3 – Hospital Appointment Desk

**Source Code:** [set3_hospital_desk.py](./set3_hospital_desk.py)

---

## Task 1: Patient Search (20,000 Records, 1,000 Lookups)

- **Linear Search (`O(n)`):** **69.26 ms**
- **Binary Search (`O(log n)`):** **0.69 ms** (**99.8x faster**)
- **Why:** On sorted `patient_id`s, Binary Search checks at most ~15 records per lookup instead of scanning up to 20,000.

---

## Task 2: Selection Sort vs. Quick Sort (2,000 Appointments)

Sorted by `(urgency, arrival_min)`:
- **Selection Sort:** **1,992 swaps**, **124.03 ms** (`O(n²)` comparisons, `O(n)` swaps)
- **Quick Sort:** **11,713 swaps**, **1.84 ms** (`O(n log n)` average time — ~67x faster)

### Typed Trace of Selection Sort
Sample `(urgency, arrival_min)` list: `[(3, 25), (1, 40), (2, 10), (1, 15), (4, 5)]`

1. **Pass 1 (`i = 0`):** Min in `0..4` is `(1, 15)` at index 3 → swap 0 & 3:  
   `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]`
2. **Pass 2 (`i = 1`):** Min in `1..4` is `(1, 40)` at index 1 → no swap:  
   `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]`
3. **Pass 3 (`i = 2`):** Min in `2..4` is `(2, 10)` at index 2 → no swap:  
   `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]`
4. **Pass 4 (`i = 3`):** Min in `3..4` is `(3, 25)` at index 3 → no swap:  
   `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]`

---

## Task 3: Double-Booked Slot Detection

- **Data Structure:** Hash `set` storing `(patient_id, slot_label)` tuples (`O(1)` average lookup, `O(n)` total).
- **Why a List Scan Is Unacceptable:** Scanning a list for each new booking takes `O(n)` per check (`O(n²)` total), which becomes too slow as hospital bookings grow.

---

## Task 4: Walk-In Queue & Recent Patients Stack

- **Walk-In Token Line:** Linked-list **Queue** (`O(1)` FIFO `enqueue`/`dequeue`), implemented from scratch.
- **Recent Patients Viewed:** Array **Stack** (`O(1)` LIFO `push`/`pop`), implemented from scratch.

---

## Task 5: Maximum Shift Appointments (DP vs. Greedy)

- **Sample Overlapping Slots:** `[(0, 10), (1, 3), (3, 6), (6, 9), (8, 12)]`
- **Greedy (Earliest Start):** Picks `(0, 10)` and blocks all shorter slots → **1 appointment**.
- **Dynamic Programming:** Evaluates non-overlapping subproblems (`O(n²)` time, `O(n)` space) → **3 appointments**: `[(1, 3), (3, 6), (6, 9)]`.

---

## Console Output

```text
=== Task 1: 1,000 Lookups over 20,000 Patient Records ===
1,000 lookups | Linear Search: 69.26 ms | Binary Search: 0.69 ms
Speedup: 99.8x faster

=== Task 2: Selection Sort vs Quick Sort (2,000 Appointments) ===
Selection Sort -> Swaps: 1992, Time: 124.03 ms
Quick Sort     -> Swaps: 11713, Time: 1.84 ms

=== Task 3: Double-Booked Slot Detection (Hash Set) ===
Double-booked appointments detected: [Appointment(appt_id=3, patient_id=501, urgency=2, arrival_min=20, slot_label='10:00')]

=== Task 4: Walk-In Queue & Recent Patients Stack ===
Serving next walk-in (FIFO): Token-01 (Ananya)
Last viewed patient (LIFO): Patient #502 - Karthik

=== Task 5: Max Non-Overlapping Appointments (DP vs Greedy) ===
Slots: [(0, 10), (1, 3), (3, 6), (6, 9), (8, 12)]
Greedy (earliest start) -> 1 appointment(s): [(0, 10)]
Dynamic Programming     -> 3 appointment(s): [(1, 3), (3, 6), (6, 9)]
```
