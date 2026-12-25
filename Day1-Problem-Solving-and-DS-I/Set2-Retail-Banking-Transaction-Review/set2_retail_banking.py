"""Day 1 - Set 2: Retail Banking Transaction Review."""

from dataclasses import dataclass
from datetime import datetime, timedelta
import random
import time


@dataclass
class Transaction:
    tx_id: int
    account_id: str
    merchant: str
    amount: float
    posting_time: datetime
    seq_order: int  # original arrival sequence for demonstrating stability


# Task 1: Binary Search vs Linear Search Comparison Counts (100,000 IDs)
def binary_search_with_count(sorted_ids: list[int], target: int) -> tuple[int, int]:
    low, high = 0, len(sorted_ids) - 1
    comparisons = 0
    while low <= high:
        mid = (low + high) // 2
        comparisons += 1
        if sorted_ids[mid] == target:
            return mid, comparisons
        if sorted_ids[mid] < target:
            low = mid + 1
        else:
            high = mid - 1
    return -1, comparisons


def linear_search_with_count(ids: list[int], target: int) -> tuple[int, int]:
    comparisons = 0
    for idx, val in enumerate(ids):
        comparisons += 1
        if val == target:
            return idx, comparisons
    return -1, comparisons


def run_task1() -> None:
    print("\n=== Task 1: Binary vs Linear Search Comparisons (100,000 IDs) ===")
    tx_ids = [1_000_000 + i * 3 for i in range(100_000)]

    best_target = tx_ids[(0 + len(tx_ids) - 1) // 2]
    worst_target = -1  # not present

    _, b_best = binary_search_with_count(tx_ids, best_target)
    _, b_worst = binary_search_with_count(tx_ids, worst_target)

    rng = random.Random(10)
    sample_targets = [tx_ids[rng.randint(0, len(tx_ids) - 1)] for _ in range(500)]
    b_avg = sum(binary_search_with_count(tx_ids, t)[1] for t in sample_targets) / len(sample_targets)

    _, l_best = linear_search_with_count(tx_ids, tx_ids[0])
    _, l_worst = linear_search_with_count(tx_ids, worst_target)
    l_avg = sum(linear_search_with_count(tx_ids, t)[1] for t in sample_targets[:100]) / 100

    print(f"Binary Search comparisons -> Best: {b_best}, Average: {b_avg:.1f}, Worst: {b_worst}")
    print(f"Linear Search comparisons -> Best: {l_best}, Average: {l_avg:.1f}, Worst: {l_worst}")


# Task 2: Stability in Insertion Sort & Merge Sort
def insertion_sort_by_date(txs: list[Transaction]) -> list[Transaction]:
    arr = txs[:]
    for i in range(1, len(arr)):
        key = arr[i]
        j = i - 1
        while j >= 0 and arr[j].posting_time > key.posting_time:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = key
    return arr


def merge_sort_by_date(txs: list[Transaction]) -> list[Transaction]:
    if len(txs) <= 1:
        return txs
    mid = len(txs) // 2
    left = merge_sort_by_date(txs[:mid])
    right = merge_sort_by_date(txs[mid:])
    merged: list[Transaction] = []
    i = j = 0
    while i < len(left) and j < len(right):
        # <= preserves original order when timestamps are equal (stability)
        if left[i].posting_time <= right[j].posting_time:
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
    merged.extend(left[i:])
    merged.extend(right[j:])
    return merged


def run_task2() -> None:
    print("\n=== Task 2: Stable Sorting (Same Timestamp Preservation) ===")
    t1 = datetime(2026, 10, 14, 10, 30, 0)
    t2 = datetime(2026, 10, 14, 10, 29, 0)
    statement = [
        Transaction(101, "ACC-1", "Salary Credit", 5000.0, t1, 1),
        Transaction(102, "ACC-1", "ATM Withdrawal", -200.0, t2, 2),
        Transaction(103, "ACC-1", "Rent Debit", -1200.0, t1, 3),
        Transaction(104, "ACC-1", "Utility Bill", -150.0, t1, 4),
    ]
    ins = insertion_sort_by_date(statement)
    mrg = merge_sort_by_date(statement)
    print("Insertion Sort order (tx_id, seq_order):", [(t.tx_id, t.seq_order) for t in ins])
    print("Merge Sort order     (tx_id, seq_order):", [(t.tx_id, t.seq_order) for t in mrg])
    print("Notice Salary Credit (101) stays before Rent Debit (103) and Utility Bill (104) at 10:30:00.")


# Task 3: Duplicate Postings Within 60 Seconds (Hash Map)
def find_duplicate_postings(txs: list[Transaction]) -> list[tuple[Transaction, Transaction]]:
    previous = {}
    flagged = []
    for current in sorted(txs, key=lambda item: item.posting_time):
        signature = (current.account_id, current.amount, current.merchant)
        prior = previous.get(signature)
        if prior is not None:
            elapsed = (current.posting_time - prior.posting_time).total_seconds()
            if elapsed <= 60:
                flagged.append((prior, current))
        previous[signature] = current
    return flagged


def run_task3() -> None:
    print("\n=== Task 3: Duplicate Postings Within 60 Seconds ===")
    base = datetime(2026, 10, 14, 12, 0, 0)
    txs = [
        Transaction(201, "ACC-9", "CoffeeShop", 5.50, base, 1),
        Transaction(202, "ACC-9", "CoffeeShop", 5.50, base + timedelta(seconds=35), 2),
        Transaction(203, "ACC-9", "CoffeeShop", 5.50, base + timedelta(seconds=180), 3),
        Transaction(204, "ACC-7", "BookStore", 24.00, base + timedelta(seconds=20), 4),
    ]
    dups = find_duplicate_postings(txs)
    for a, b in dups:
        print(f"Duplicate alert: tx {a.tx_id} & tx {b.tx_id} ({a.account_id}, {a.merchant}, {a.amount})")


# Task 4: Queue & Stack Implemented Without Library Collections
class ManualQueue:
    class _Node:
        def __init__(self, item: str) -> None:
            self.item = item
            self.next: "ManualQueue._Node | None" = None

    def __init__(self) -> None:
        self._front: ManualQueue._Node | None = None
        self._rear: ManualQueue._Node | None = None

    def enqueue(self, item: str) -> None:
        node = self._Node(item)
        if self._rear is None:
            self._front = self._rear = node
        else:
            self._rear.next = node
            self._rear = node

    def dequeue(self) -> str:
        if self._front is None:
            raise IndexError("Queue is empty")
        val = self._front.item
        self._front = self._front.next
        if self._front is None:
            self._rear = None
        return val


class ManualStack:
    def __init__(self) -> None:
        self._data: list[str] = []

    def push(self, item: str) -> None:
        self._data.append(item)

    def pop(self) -> str:
        if not self._data:
            raise IndexError("Stack is empty")
        return self._data.pop()


def run_task4() -> None:
    print("\n=== Task 4: Manual-Review Queue & Reverse-Adjustment Stack ===")
    review_q = ManualQueue()
    review_q.enqueue("TX-201 (Flagged)")
    review_q.enqueue("TX-202 (Flagged)")
    print("Next to review (FIFO):", review_q.dequeue())

    adj_stack = ManualStack()
    adj_stack.push("Adj #1: +50.00 fee waiver")
    adj_stack.push("Adj #2: -15.00 chargeback")
    print("Reverse last adjustment (LIFO):", adj_stack.pop())


# Task 5: Divide-and-Conquer Min/Max vs Brute-Force Scan
def minmax_divide_conquer(amounts: list[float], low: int, high: int) -> tuple[float, float, int]:
    """Return (min_val, max_val, comparisons)."""
    if low == high:
        return amounts[low], amounts[low], 0
    if high == low + 1:
        if amounts[low] < amounts[high]:
            return amounts[low], amounts[high], 1
        return amounts[high], amounts[low], 1

    mid = (low + high) // 2
    min_l, max_l, c1 = minmax_divide_conquer(amounts, low, mid)
    min_r, max_r, c2 = minmax_divide_conquer(amounts, mid + 1, high)
    overall_min = min_l if min_l < min_r else min_r
    overall_max = max_l if max_l > max_r else max_r
    return overall_min, overall_max, c1 + c2 + 2


def minmax_bruteforce(amounts: list[float]) -> tuple[float, float, int]:
    cur_min = cur_max = amounts[0]
    comparisons = 0
    for val in amounts[1:]:
        comparisons += 1
        if val < cur_min:
            cur_min = val
        comparisons += 1
        if val > cur_max:
            cur_max = val
    return cur_min, cur_max, comparisons


def run_task5() -> None:
    print("\n=== Task 5: Divide-and-Conquer Min/Max vs Brute-Force (50,000 amounts) ===")
    rng = random.Random(99)
    amounts = [round(rng.uniform(1.0, 50_000.0), 2) for _ in range(50_000)]

    t0 = time.perf_counter()
    dc_min, dc_max, dc_cmp = minmax_divide_conquer(amounts, 0, len(amounts) - 1)
    dc_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    bf_min, bf_max, bf_cmp = minmax_bruteforce(amounts)
    bf_ms = (time.perf_counter() - t0) * 1000

    assert dc_min == bf_min and dc_max == bf_max
    print(f"Min: {dc_min:.2f}, Max: {dc_max:.2f}")
    print(f"Divide & Conquer -> {dc_cmp} comparisons ({dc_ms:.2f} ms)")
    print(f"Brute-Force Scan -> {bf_cmp} comparisons ({bf_ms:.2f} ms)")


def main() -> None:
    run_task1()
    run_task2()
    run_task3()
    run_task4()
    run_task5()


if __name__ == "__main__":
    main()
