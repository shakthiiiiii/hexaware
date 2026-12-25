"""Day 2 - Set 3: Logistics Network and Delivery Windows."""

from collections import deque
import re


# Task 1: Hub Codes BST + Tree Height + Effect of Sorted Input
class HubNode:
    def __init__(self, code):
        self.code = code
        self.left = None
        self.right = None


class HubBST:
    def __init__(self):
        self.root = None

    def insert(self, code):
        if self.root is None:
            self.root = HubNode(code)
            return
        curr = self.root
        while True:
            if code < curr.code:
                if curr.left is None:
                    curr.left = HubNode(code)
                    return
                curr = curr.left
            elif code > curr.code:
                if curr.right is None:
                    curr.right = HubNode(code)
                    return
                curr = curr.right
            else:
                return

    def search(self, code):
        curr = self.root
        while curr:
            if code == curr.code:
                return True
            curr = curr.left if code < curr.code else curr.right
        return False

    def height(self):
        def _h(node):
            if node is None:
                return -1  # edge-based height: empty = -1, single node = 0
            return 1 + max(_h(node.left), _h(node.right))

        return _h(self.root)


def run_task1():
    print("\n=== Task 1: Hub Codes BST & Height ===")
    balanced_order = ["MAA", "DEL", "BLR", "HYD", "BOM", "CCU", "PNQ"]
    bst1 = HubBST()
    for code in balanced_order:
        bst1.insert(code)
    print(f"Insertion order {balanced_order} -> Height: {bst1.height()} | Search 'HYD': {bst1.search('HYD')}")

    sorted_order = sorted(balanced_order)
    bst2 = HubBST()
    for code in sorted_order:
        bst2.insert(code)
    print(f"Sorted order    {sorted_order} -> Height: {bst2.height()} (skewed right)")


# Task 2: Parcel Tracking Hash Map (Detect Double Scan at Same Hub)
def detect_double_hub_scans(scan_events):
    """scan_events: list of (tracking_id, hub_code)."""
    parcel_hubs = {}
    double_scans = []
    for tracking_id, hub_code in scan_events:
        hubs = parcel_hubs.setdefault(tracking_id, set())
        if hub_code in hubs:
            double_scans.append((tracking_id, hub_code))
        else:
            hubs.add(hub_code)
    return double_scans


def run_task2():
    print("\n=== Task 2: Parcel Double-Scan Check (Hash Map) ===")
    events = [
        ("TRK-101", "MAA"),
        ("TRK-102", "BLR"),
        ("TRK-101", "HYD"),
        ("TRK-101", "MAA"),  # scanned twice at MAA
        ("TRK-102", "BLR"),  # scanned twice at BLR
    ]
    print("Double-scanned parcels:", detect_double_hub_scans(events))


# Task 3: 10-Hub Adjacency List (BFS Fewest Hops & DFS Reachable Hubs)
def bfs_fewest_hops(adj, start, target):
    frontier = deque([start])
    parent = {start: None}
    while frontier:
        hub = frontier.popleft()
        if hub == target:
            route = []
            while hub is not None:
                route.append(hub)
                hub = parent[hub]
            return route[::-1]
        for next_hub in adj.get(hub, []):
            if next_hub not in parent:
                parent[next_hub] = hub
                frontier.append(next_hub)
    return []


def dfs_reachable(adj, start):
    visited = set()
    order = []

    def _dfs(node):
        visited.add(node)
        order.append(node)
        for neighbor in adj.get(node, []):
            if neighbor not in visited:
                _dfs(neighbor)

    _dfs(start)
    return order


def run_task3():
    print("\n=== Task 3: 10-Hub Network (BFS Fewest Hops & DFS Reachability) ===")
    adj = {
        "DEPOT": ["MAA", "BLR", "HYD"],
        "MAA": ["DEPOT", "CCU"],
        "BLR": ["DEPOT", "COK", "PNQ"],
        "HYD": ["DEPOT", "NAG", "DEL"],
        "CCU": ["MAA", "GAU"],
        "COK": ["BLR"],
        "PNQ": ["BLR", "BOM"],
        "BOM": ["PNQ", "DEL"],
        "NAG": ["HYD"],
        "DEL": ["HYD", "BOM"],
        "GAU": ["CCU"],
    }
    print("Fewest hops DEPOT -> BOM:", bfs_fewest_hops(adj, "DEPOT", "BOM"))
    print("Reachable from DEPOT (DFS):", dfs_reachable(adj, "DEPOT"))


# Task 4: Highest-Average 4-Hour Window (Sliding Window)
def best_four_hour_window(hourly_counts):
    k = 4
    curr_sum = sum(hourly_counts[:k])
    best_sum = curr_sum
    best_start = 0
    for i in range(k, len(hourly_counts)):
        curr_sum += hourly_counts[i] - hourly_counts[i - k]
        if curr_sum > best_sum:
            best_sum = curr_sum
            best_start = i - k + 1
    return best_start, best_start + k - 1, best_sum / k


def run_task4():
    print("\n=== Task 4: Highest-Average 4-Hour Window ===")
    hourly = [120, 150, 180, 210, 400, 450, 480, 420, 200, 160, 130, 110]
    s, e, avg = best_four_hour_window(hourly)
    print(f"Hourly counts: {hourly}")
    print(f"Best 4-hour window: hours {s}..{e} | Average: {avg:.2f} parcels/hr")


# Task 5: Two-Pointer Hub-Code Palindrome Check
def is_route_palindrome(route_desc):
    tokens = [tok.upper() for tok in re.split(r"[^A-Za-z0-9]+", route_desc) if tok]
    left, right = 0, len(tokens) - 1
    while left < right:
        if tokens[left] != tokens[right]:
            return False
        left += 1
        right -= 1
    return True


def run_task5():
    print("\n=== Task 5: Two-Pointer Route Palindrome Check ===")
    r1 = "MAA -> blr / HYD - Blr -> maa"
    r2 = "MAA -> BLR -> DEL"
    print(f"'{r1}' -> {is_route_palindrome(r1)}")
    print(f"'{r2}' -> {is_route_palindrome(r2)}")


def main():
    run_task1()
    run_task2()
    run_task3()
    run_task4()
    run_task5()


if __name__ == "__main__":
    main()
