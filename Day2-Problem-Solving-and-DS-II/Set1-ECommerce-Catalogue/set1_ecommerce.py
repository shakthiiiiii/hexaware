"""Day 2 - Set 1: E-Commerce Catalogue and Traffic Analysis."""

from collections import deque
import random
import time


# Task 1: Binary Search Tree of Product Categories (15 categories)
class CategoryNode:
    def __init__(self, name):
        self.name = name
        self.left = None
        self.right = None


class CategoryBST:
    def __init__(self):
        self.root = None

    def insert(self, name):
        if self.root is None:
            self.root = CategoryNode(name)
            return
        curr = self.root
        while True:
            if name < curr.name:
                if curr.left is None:
                    curr.left = CategoryNode(name)
                    return
                curr = curr.left
            elif name > curr.name:
                if curr.right is None:
                    curr.right = CategoryNode(name)
                    return
                curr = curr.right
            else:
                return

    def search(self, name):
        curr = self.root
        while curr is not None:
            if name == curr.name:
                return True
            curr = curr.left if name < curr.name else curr.right
        return False

    def inorder(self):
        res = []

        def _walk(node):
            if node:
                _walk(node.left)
                res.append(node.name)
                _walk(node.right)

        _walk(self.root)
        return res

    def preorder(self):
        res = []

        def _walk(node):
            if node:
                res.append(node.name)
                _walk(node.left)
                _walk(node.right)

        _walk(self.root)
        return res

    def postorder(self):
        res = []

        def _walk(node):
            if node:
                _walk(node.left)
                _walk(node.right)
                res.append(node.name)

        _walk(self.root)
        return res


def run_task1():
    print("\n=== Task 1: Category BST (15 Categories) ===")
    categories = [
        "Electronics", "Apparel", "Home", "Books", "Grocery",
        "Beauty", "Sports", "Toys", "Automotive", "Garden",
        "Furniture", "Kitchen", "Health", "Office", "PetSupplies",
    ]
    bst = CategoryBST()
    for cat in categories:
        bst.insert(cat)

    print("Search 'Kitchen':", bst.search("Kitchen"))
    print("Search 'Jewelry':", bst.search("Jewelry"))
    print("Inorder  :", bst.inorder())
    print("Preorder :", bst.preorder())
    print("Postorder:", bst.postorder())


# Task 2: Hash Table with Chaining vs Built-in Dict (100,000 SKUs)
class ChainedHashTable:
    def __init__(self, capacity=16):
        self.capacity = capacity
        self.buckets = [[] for _ in range(capacity)]

    def _hash(self, key):
        return sum(ord(ch) for ch in key) % self.capacity

    def put(self, key, value):
        idx = self._hash(key)
        bucket = self.buckets[idx]
        for i, (k, _) in enumerate(bucket):
            if k == key:
                bucket[i] = (key, value)
                return idx
        bucket.append((key, value))
        return idx

    def get(self, key):
        idx = self._hash(key)
        for k, v in self.buckets[idx]:
            if k == key:
                return v
        return None


def run_task2():
    print("\n=== Task 2: Chained Hash Table vs Built-in Dict (100,000 SKUs) ===")
    small_ht = ChainedHashTable(capacity=8)
    # "AB" (65+66=131 % 8 = 3) and "BA" (66+65=131 % 8 = 3) collide in bucket 3
    b1 = small_ht.put("AB", "Wireless Mouse")
    b2 = small_ht.put("BA", "USB-C Hub")
    print(f"Collision demo -> 'AB' bucket={b1}, 'BA' bucket={b2}, bucket[{b1}]={small_ht.buckets[b1]}")

    skus = [f"SKU-{i:06d}" for i in range(100_000)]
    large_ht = ChainedHashTable(capacity=131_072)
    builtin_map = {}
    for i, sku in enumerate(skus):
        large_ht.put(sku, i)
        builtin_map[sku] = i

    rng = random.Random(42)
    queries = [skus[rng.randint(0, 99_999)] for _ in range(10_000)]

    t0 = time.perf_counter()
    for q in queries:
        large_ht.get(q)
    custom_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    for q in queries:
        builtin_map.get(q)
    builtin_ms = (time.perf_counter() - t0) * 1000

    print(f"10,000 lookups across 100,000 SKUs -> Custom HashTable: {custom_ms:.2f} ms | Built-in dict: {builtin_ms:.2f} ms")


# Task 3: Microservice Deployment Dependencies (Topological Sort & Cycle Detection)
def topological_deploy_order(services, dependencies):
    """Return (valid_order, has_cycle) using Kahn's BFS algorithm.
    Edge (u, v) means u must deploy before v.
    """
    adj = {s: [] for s in services}
    indegree = {s: 0 for s in services}
    for prereq, svc in dependencies:
        adj[prereq].append(svc)
        indegree[svc] += 1

    queue = deque([s for s in services if indegree[s] == 0])
    order = []
    while queue:
        curr = queue.popleft()
        order.append(curr)
        for nxt in adj[curr]:
            indegree[nxt] -= 1
            if indegree[nxt] == 0:
                queue.append(nxt)

    has_cycle = len(order) != len(services)
    return order, has_cycle


def run_task3():
    print("\n=== Task 3: Microservice Deployment Order & Cycle Detection ===")
    services = ["auth", "inventory", "pricing", "cart", "checkout", "gateway"]
    deps = [
        ("auth", "gateway"),
        ("inventory", "pricing"),
        ("pricing", "cart"),
        ("cart", "checkout"),
        ("auth", "checkout"),
    ]
    order, cycle = topological_deploy_order(services, deps)
    print("Valid deployment order:", order, "| Circular dependency:", cycle)

    cyclic_deps = deps + [("checkout", "pricing")]
    _, cycle2 = topological_deploy_order(services, cyclic_deps)
    print("With checkout -> pricing added | Circular dependency detected:", cycle2)


# Task 4: Busiest Continuous 3-Hour Window (Sliding Window over 24h = 1440 mins)
def busiest_three_hour_window(rpm):
    width = 180
    running = sum(rpm[:width])
    peak, start = running, 0
    for end in range(width, len(rpm)):
        running += rpm[end] - rpm[end - width]
        if running > peak:
            peak, start = running, end - width + 1
    return start, start + width - 1, peak


def run_task4():
    print("\n=== Task 4: Busiest 3-Hour Window (Sliding Window) ===")
    rng = random.Random(7)
    rpm = [rng.randint(80, 150) for _ in range(1440)]
    # Simulate evening peak between 18:00 (1080) and 21:00 (1260)
    for m in range(1080, 1260):
        rpm[m] = rng.randint(400, 520)

    start_m, end_m, total_req = busiest_three_hour_window(rpm)
    print(
        f"Busiest 3h window: minute {start_m} ({start_m // 60:02d}:{start_m % 60:02d}) "
        f"to {end_m} ({end_m // 60:02d}:{end_m % 60:02d}) | Total requests: {total_req}"
    )


# Task 5: Two-Pointer Pair Sum for Gift Card Value
def find_gift_card_pairs(sorted_orders, target):
    left, right = 0, len(sorted_orders) - 1
    pairs = []
    while left < right:
        s = sorted_orders[left] + sorted_orders[right]
        if s == target:
            pairs.append((sorted_orders[left], sorted_orders[right]))
            left += 1
            right -= 1
        elif s < target:
            left += 1
        else:
            right -= 1
    return pairs


def run_task5():
    print("\n=== Task 5: Two-Pointer Gift Card Pairs ===")
    order_values = [15, 25, 40, 50, 60, 75, 85, 100, 120]
    gift_card = 100
    print(f"Sorted orders: {order_values} | Gift card: {gift_card}")
    print("Matching pairs:", find_gift_card_pairs(order_values, gift_card))


def main():
    run_task1()
    run_task2()
    run_task3()
    run_task4()
    run_task5()


if __name__ == "__main__":
    main()
