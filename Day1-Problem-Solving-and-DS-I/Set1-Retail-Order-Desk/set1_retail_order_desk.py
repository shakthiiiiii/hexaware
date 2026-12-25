"""Day 1 - Set 1: Retail Order Desk."""

from collections import deque
import csv
from dataclasses import dataclass
from datetime import datetime, timedelta
from pathlib import Path
import random
import time


@dataclass
class Order:
    order_id: int
    customer_id: int
    amount: float
    created_at: str


def generate_orders_csv(csv_path: Path, count: int = 50_000) -> None:
    """Create a deterministic orders.csv dataset with intentional duplicates."""
    rng = random.Random(42)
    base_time = datetime(2026, 10, 14, 9, 0, 0)

    with csv_path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["orderId", "customerId", "amount", "createdAt"])

        for idx in range(1, count + 1):
            order_id = 100_000 + idx
            customer_id = rng.randint(1, 15_000)
            amount = round(rng.uniform(10.0, 2500.0), 2)
            ts = base_time + timedelta(seconds=rng.randint(0, 86_399))

            # Inject a few realistic duplicate submissions within the same minute
            if idx in (250, 1250, 25_000):
                customer_id = 5001 + (idx % 3)
                amount = 499.99
                ts = base_time + timedelta(minutes=15, seconds=10)
            elif idx in (251, 1251, 25_001):
                customer_id = 5001 + ((idx - 1) % 3)
                amount = 499.99
                ts = base_time + timedelta(minutes=15, seconds=42)

            writer.writerow([order_id, customer_id, f"{amount:.2f}", ts.strftime("%Y-%m-%d %H:%M:%S")])


def load_orders(csv_path: Path) -> list[Order]:
    """Load orders from CSV into a list of Order objects."""
    orders: list[Order] = []
    with csv_path.open("r", newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        for row in reader:
            orders.append(
                Order(
                    order_id=int(row["orderId"]),
                    customer_id=int(row["customerId"]),
                    amount=float(row["amount"]),
                    created_at=row["createdAt"],
                )
            )
    return orders


# Task 1: Linear Search vs Binary Search
def linear_search_order(orders: list[Order], target_id: int) -> Order | None:
    return next((entry for entry in orders if entry.order_id == target_id), None)


def binary_search_order(orders: list[Order], target_id: int) -> Order | None:
    low, high = 0, len(orders) - 1
    while low <= high:
        mid = (low + high) // 2
        if orders[mid].order_id == target_id:
            return orders[mid]
        if orders[mid].order_id < target_id:
            low = mid + 1
        else:
            high = mid - 1
    return None


def run_task1(orders: list[Order]) -> None:
    print("\n=== Task 1: Linear Search vs Binary Search (50,000 orders) ===")
    sorted_orders = sorted(orders, key=lambda o: o.order_id)
    rng = random.Random(7)
    targets = [sorted_orders[rng.randint(0, len(sorted_orders) - 1)].order_id for _ in range(500)]
    targets.append(999_999)  # missing ID

    t0 = time.perf_counter()
    for tid in targets:
        linear_search_order(sorted_orders, tid)
    linear_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    for tid in targets:
        binary_search_order(sorted_orders, tid)
    binary_ms = (time.perf_counter() - t0) * 1000

    sample = binary_search_order(sorted_orders, targets[0])
    print(f"Sample lookup Order {targets[0]} -> {sample}")
    print(f"501 lookups | Linear Search: {linear_ms:.3f} ms | Binary Search: {binary_ms:.3f} ms")
    print(f"Speedup: {linear_ms / binary_ms:.1f}x faster with Binary Search")


# Task 2: O(n^2) Selection Sort vs O(n log n) Merge Sort vs Built-in Sort
def selection_sort_desc(orders: list[Order]) -> list[Order]:
    arr = orders[:]
    n = len(arr)
    for i in range(n):
        max_idx = i
        for j in range(i + 1, n):
            if arr[j].amount > arr[max_idx].amount:
                max_idx = j
        if max_idx != i:
            arr[i], arr[max_idx] = arr[max_idx], arr[i]
    return arr


def merge_sort_desc(orders: list[Order]) -> list[Order]:
    if len(orders) <= 1:
        return orders
    mid = len(orders) // 2
    left = merge_sort_desc(orders[:mid])
    right = merge_sort_desc(orders[mid:])
    merged: list[Order] = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i].amount >= right[j].amount:
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
    merged.extend(left[i:])
    merged.extend(right[j:])
    return merged


def run_task2(orders: list[Order]) -> None:
    print("\n=== Task 2: Sorting 10,000 Orders by Amount (Descending) ===")
    subset = orders[:10_000]

    t0 = time.perf_counter()
    sel_sorted = selection_sort_desc(subset)
    sel_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    mrg_sorted = merge_sort_desc(subset)
    mrg_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    py_sorted = sorted(subset, key=lambda o: o.amount, reverse=True)
    py_ms = (time.perf_counter() - t0) * 1000

    assert [o.amount for o in sel_sorted] == [o.amount for o in py_sorted]
    assert [o.amount for o in mrg_sorted] == [o.amount for o in py_sorted]

    print(f"Selection Sort O(n^2):     {sel_ms:.2f} ms")
    print(f"Merge Sort O(n log n):     {mrg_ms:.2f} ms")
    print(f"Built-in Timsort (C):      {py_ms:.2f} ms")
    print(f"Top 3 amounts: {[round(o.amount, 2) for o in py_sorted[:3]]}")


# Task 3: Hash-Based Duplicate Order Detection (Same customerId, amount, minute)
def find_duplicate_orders(orders: list[Order]) -> list[tuple[Order, Order]]:
    first_by_key = {}
    matches = []
    for entry in orders:
        signature = (entry.customer_id, entry.amount, entry.created_at[:16])
        if signature in first_by_key:
            matches.append((first_by_key[signature], entry))
        else:
            first_by_key[signature] = entry
    return matches


def run_task3(orders: list[Order]) -> None:
    print("\n=== Task 3: Duplicate Order Detection (Hash Map) ===")
    dups = find_duplicate_orders(orders)
    print(f"Total orders scanned: {len(orders)} | Duplicate pairs flagged: {len(dups)}")
    for first, second in dups:
        print(
            f"  Duplicate -> Customer {first.customer_id}, Amount {first.amount:.2f}: "
            f"Order {first.order_id} ({first.created_at}) & Order {second.order_id} ({second.created_at})"
        )


# Task 4: Custom Stack & Queue vs Built-in Equivalents
class CustomStack:
    def __init__(self) -> None:
        self._items: list[str] = []

    def push(self, item: str) -> None:
        self._items.append(item)

    def pop(self) -> str:
        if not self._items:
            raise IndexError("Pop from empty stack")
        return self._items.pop()

    def peek(self) -> str:
        return self._items[-1]


class CustomQueue:
    """Linked-list backed FIFO Queue with O(1) enqueue and dequeue."""

    class _Node:
        def __init__(self, value: int) -> None:
            self.value = value
            self.next: "CustomQueue._Node | None" = None

    def __init__(self) -> None:
        self._head: CustomQueue._Node | None = None
        self._tail: CustomQueue._Node | None = None

    def enqueue(self, value: int) -> None:
        node = self._Node(value)
        if self._tail is None:
            self._head = self._tail = node
        else:
            self._tail.next = node
            self._tail = node

    def dequeue(self) -> int:
        if self._head is None:
            raise IndexError("Dequeue from empty queue")
        val = self._head.value
        self._head = self._head.next
        if self._head is None:
            self._tail = None
        return val


def run_task4() -> None:
    print("\n=== Task 4: Custom Stack & Queue vs Built-ins ===")
    edit_stack = CustomStack()
    edit_stack.push("Edit #1: Change qty to 2")
    edit_stack.push("Edit #2: Apply promo SAVE10")
    print(f"CustomStack undo -> {edit_stack.pop()}")

    builtin_stack: list[str] = []
    builtin_stack.append("Edit #1: Change qty to 2")
    builtin_stack.append("Edit #2: Apply promo SAVE10")
    print(f"Built-in list undo -> {builtin_stack.pop()}")

    dispatch_q = CustomQueue()
    for oid in (100001, 100002, 100003):
        dispatch_q.enqueue(oid)
    print(f"CustomQueue dispatch -> {dispatch_q.dequeue()}, {dispatch_q.dequeue()}")

    builtin_q: deque[int] = deque()
    for oid in (100001, 100002, 100003):
        builtin_q.append(oid)
    print(f"Built-in deque dispatch -> {builtin_q.popleft()}, {builtin_q.popleft()}")


# Task 5: Minimum Coins/Notes (Greedy vs Dynamic Programming)
def min_coins_greedy(denominations: list[int], amount: int) -> list[int]:
    result: list[int] = []
    remaining = amount
    for coin in sorted(denominations, reverse=True):
        while remaining >= coin:
            remaining -= coin
            result.append(coin)
    if remaining != 0:
        raise ValueError("Cannot make exact change with greedy")
    return result


def min_coins_dp(denominations: list[int], amount: int) -> list[int]:
    dp = [amount + 1] * (amount + 1)
    choice = [-1] * (amount + 1)
    dp[0] = 0
    for a in range(1, amount + 1):
        for coin in denominations:
            if coin <= a and dp[a - coin] + 1 < dp[a]:
                dp[a] = dp[a - coin] + 1
                choice[a] = coin
    if dp[amount] > amount:
        raise ValueError("Cannot make exact change")
    coins: list[int] = []
    curr = amount
    while curr > 0:
        c = choice[curr]
        coins.append(c)
        curr -= c
    return coins


def run_task5() -> None:
    print("\n=== Task 5: Refund Change (Greedy vs Dynamic Programming) ===")
    standard = [1, 2, 5, 10, 20, 50, 100, 500]
    g_std = min_coins_greedy(standard, 386)
    print(f"Standard INR (386): Greedy uses {len(g_std)} notes/coins -> {g_std}")

    non_canonical = [1, 3, 4]
    amount = 6
    g_fail = min_coins_greedy(non_canonical, amount)
    dp_opt = min_coins_dp(non_canonical, amount)
    print(f"Non-canonical {non_canonical} for amount {amount}:")
    print(f"  Greedy gives {len(g_fail)} coins -> {g_fail} (suboptimal)")
    print(f"  DP gives     {len(dp_opt)} coins -> {dp_opt} (optimal)")


def main() -> None:
    csv_path = Path(__file__).parent / "orders.csv"
    if not csv_path.exists():
        generate_orders_csv(csv_path, count=50_000)
    orders = load_orders(csv_path)

    run_task1(orders)
    run_task2(orders)
    run_task3(orders)
    run_task4()
    run_task5()


if __name__ == "__main__":
    main()
