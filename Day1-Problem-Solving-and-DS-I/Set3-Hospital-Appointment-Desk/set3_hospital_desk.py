"""Day 1 - Set 3: Hospital Appointment Desk."""

from dataclasses import dataclass
import random
import time


@dataclass
class PatientRecord:
    patient_id: int
    name: str


@dataclass
class Appointment:
    appt_id: int
    patient_id: int
    urgency: int  # 1 = Critical (highest priority), 5 = Routine
    arrival_min: int  # minutes from shift start
    slot_label: str


# Task 1: Linear vs Binary Search over 20,000 Patient Records (1,000 lookups)
def linear_search_patient(records: list[PatientRecord], pid: int) -> PatientRecord | None:
    for rec in records:
        if rec.patient_id == pid:
            return rec
    return None


def binary_search_patient(records: list[PatientRecord], pid: int) -> PatientRecord | None:
    low, high = 0, len(records) - 1
    while low <= high:
        mid = (low + high) // 2
        if records[mid].patient_id == pid:
            return records[mid]
        if records[mid].patient_id < pid:
            low = mid + 1
        else:
            high = mid - 1
    return None


def run_task1() -> None:
    print("\n=== Task 1: 1,000 Lookups over 20,000 Patient Records ===")
    records = [PatientRecord(10_000 + i, f"Patient-{i}") for i in range(20_000)]
    rng = random.Random(5)
    targets = [records[rng.randint(0, 19_999)].patient_id for _ in range(1_000)]

    t0 = time.perf_counter()
    for tid in targets:
        linear_search_patient(records, tid)
    lin_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    for tid in targets:
        binary_search_patient(records, tid)
    bin_ms = (time.perf_counter() - t0) * 1000

    print(f"1,000 lookups | Linear Search: {lin_ms:.2f} ms | Binary Search: {bin_ms:.2f} ms")
    print(f"Speedup: {lin_ms / bin_ms:.1f}x faster")


# Task 2: Selection Sort vs Quick Sort (Urgency, then Arrival Time)
def _appt_key(a: Appointment) -> tuple[int, int]:
    return (a.urgency, a.arrival_min)


def selection_sort_appts(appts: list[Appointment]) -> tuple[list[Appointment], int]:
    arr = appts[:]
    swaps = 0
    n = len(arr)
    for i in range(n):
        min_idx = i
        for j in range(i + 1, n):
            if _appt_key(arr[j]) < _appt_key(arr[min_idx]):
                min_idx = j
        if min_idx != i:
            arr[i], arr[min_idx] = arr[min_idx], arr[i]
            swaps += 1
    return arr, swaps


def quick_sort_appts(appts: list[Appointment]) -> tuple[list[Appointment], int]:
    arr = appts[:]
    swaps = 0

    def _partition(low: int, high: int) -> int:
        nonlocal swaps
        pivot_idx = (low + high) // 2
        arr[pivot_idx], arr[high] = arr[high], arr[pivot_idx]
        swaps += 1
        pivot_key = _appt_key(arr[high])
        i = low - 1
        for j in range(low, high):
            if _appt_key(arr[j]) <= pivot_key:
                i += 1
                if i != j:
                    arr[i], arr[j] = arr[j], arr[i]
                    swaps += 1
        if i + 1 != high:
            arr[i + 1], arr[high] = arr[high], arr[i + 1]
            swaps += 1
        return i + 1

    def _quicksort(low: int, high: int) -> None:
        if low < high:
            p = _partition(low, high)
            _quicksort(low, p - 1)
            _quicksort(p + 1, high)

    _quicksort(0, len(arr) - 1)
    return arr, swaps


def run_task2() -> None:
    print("\n=== Task 2: Selection Sort vs Quick Sort (2,000 Appointments) ===")
    rng = random.Random(21)
    appts = [
        Appointment(i, 1000 + i, rng.randint(1, 5), rng.randint(0, 480), f"Slot-{i%20}")
        for i in range(2_000)
    ]

    t0 = time.perf_counter()
    sel_sorted, sel_swaps = selection_sort_appts(appts)
    sel_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    qs_sorted, qs_swaps = quick_sort_appts(appts)
    qs_ms = (time.perf_counter() - t0) * 1000

    assert [_appt_key(a) for a in sel_sorted] == [_appt_key(a) for a in qs_sorted]
    print(f"Selection Sort -> Swaps: {sel_swaps}, Time: {sel_ms:.2f} ms")
    print(f"Quick Sort     -> Swaps: {qs_swaps}, Time: {qs_ms:.2f} ms")


# Task 3: Double-Booked Slot Detection Using a Hash Set
def find_double_bookings(appts: list[Appointment]) -> list[Appointment]:
    occupied = set()
    conflicts = []
    for appointment in appts:
        slot = (appointment.patient_id, appointment.slot_label)
        if slot in occupied:
            conflicts.append(appointment)
        occupied.add(slot)
    return conflicts


def run_task3() -> None:
    print("\n=== Task 3: Double-Booked Slot Detection (Hash Set) ===")
    sample = [
        Appointment(1, 501, 2, 10, "10:00"),
        Appointment(2, 502, 1, 15, "10:00"),
        Appointment(3, 501, 2, 20, "10:00"),  # double-booked
        Appointment(4, 501, 3, 25, "11:00"),
    ]
    conflicts = find_double_bookings(sample)
    print(f"Double-booked appointments detected: {conflicts}")


# Task 4: Walk-in Queue & Recent-Patients Stack From Scratch
class WalkInQueue:
    class _Node:
        def __init__(self, token: str) -> None:
            self.token = token
            self.next: "WalkInQueue._Node | None" = None

    def __init__(self) -> None:
        self._head: WalkInQueue._Node | None = None
        self._tail: WalkInQueue._Node | None = None

    def enqueue(self, token: str) -> None:
        node = self._Node(token)
        if self._tail is None:
            self._head = self._tail = node
        else:
            self._tail.next = node
            self._tail = node

    def dequeue(self) -> str:
        if self._head is None:
            raise IndexError("Walk-in queue is empty")
        tok = self._head.token
        self._head = self._head.next
        if self._head is None:
            self._tail = None
        return tok


class RecentPatientsStack:
    def __init__(self) -> None:
        self._items: list[str] = []

    def push(self, patient_name: str) -> None:
        self._items.append(patient_name)

    def pop(self) -> str:
        if not self._items:
            raise IndexError("History stack is empty")
        return self._items.pop()


def run_task4() -> None:
    print("\n=== Task 4: Walk-In Queue & Recent Patients Stack ===")
    q = WalkInQueue()
    q.enqueue("Token-01 (Ananya)")
    q.enqueue("Token-02 (Rahul)")
    print("Serving next walk-in (FIFO):", q.dequeue())

    history = RecentPatientsStack()
    history.push("Patient #501 - Meera")
    history.push("Patient #502 - Karthik")
    print("Last viewed patient (LIFO):", history.pop())


# Task 5: Max Appointments in a Shift (DP vs Greedy Comparison)
def max_appts_greedy_earliest_start(intervals: list[tuple[int, int]]) -> list[tuple[int, int]]:
    """Greedy by earliest start time (known to fail on long early slots)."""
    chosen: list[tuple[int, int]] = []
    last_end = -1
    for start, end in sorted(intervals, key=lambda x: (x[0], x[1])):
        if start >= last_end:
            chosen.append((start, end))
            last_end = end
    return chosen


def max_appts_dp(intervals: list[tuple[int, int]]) -> list[tuple[int, int]]:
    """Dynamic Programming (bottom-up) for maximum non-overlapping appointments."""
    sorted_iv = sorted(intervals, key=lambda x: x[1])
    n = len(sorted_iv)
    # p[i] = index of latest non-overlapping interval before i
    p = [-1] * n
    for i in range(n):
        for j in range(i - 1, -1, -1):
            if sorted_iv[j][1] <= sorted_iv[i][0]:
                p[i] = j
                break

    dp = [0] * (n + 1)
    take = [False] * n
    for i in range(n):
        include_val = 1 + (dp[p[i] + 1] if p[i] != -1 else 0)
        exclude_val = dp[i]
        if include_val > exclude_val:
            dp[i + 1] = include_val
            take[i] = True
        else:
            dp[i + 1] = exclude_val

    selected: list[tuple[int, int]] = []
    idx = n - 1
    while idx >= 0:
        if take[idx]:
            selected.append(sorted_iv[idx])
            idx = p[idx]
        else:
            idx -= 1
    selected.reverse()
    return selected


def run_task5() -> None:
    print("\n=== Task 5: Max Non-Overlapping Appointments (DP vs Greedy) ===")
    # Slot (0, 10) starts earliest, blocking 3 shorter appointments
    slots = [(0, 10), (1, 3), (3, 6), (6, 9), (8, 12)]
    greedy_res = max_appts_greedy_earliest_start(slots)
    dp_res = max_appts_dp(slots)
    print(f"Slots: {slots}")
    print(f"Greedy (earliest start) -> {len(greedy_res)} appointment(s): {greedy_res}")
    print(f"Dynamic Programming     -> {len(dp_res)} appointment(s): {dp_res}")


def main() -> None:
    run_task1()
    run_task2()
    run_task3()
    run_task4()
    run_task5()


if __name__ == "__main__":
    main()
