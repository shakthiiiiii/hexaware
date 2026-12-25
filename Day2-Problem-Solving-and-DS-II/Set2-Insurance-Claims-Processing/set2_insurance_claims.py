"""Day 2 - Set 2: Insurance Claims Processing."""

from collections import deque


# Task 1: BST of Claim IDs
class ClaimNode:
    def __init__(self, claim_id):
        self.claim_id = claim_id
        self.left = None
        self.right = None


class ClaimBST:
    def __init__(self):
        self.root = None

    def insert(self, claim_id):
        if self.root is None:
            self.root = ClaimNode(claim_id)
            return
        curr = self.root
        while True:
            if claim_id < curr.claim_id:
                if curr.left is None:
                    curr.left = ClaimNode(claim_id)
                    return
                curr = curr.left
            elif claim_id > curr.claim_id:
                if curr.right is None:
                    curr.right = ClaimNode(claim_id)
                    return
                curr = curr.right
            else:
                return  # ignore duplicate IDs

    def search(self, claim_id):
        curr = self.root
        while curr:
            if claim_id == curr.claim_id:
                return True
            curr = curr.left if claim_id < curr.claim_id else curr.right
        return False

    def traversals(self):
        inorder, preorder, postorder = [], [], []

        def _walk(node):
            if not node:
                return
            preorder.append(node.claim_id)
            _walk(node.left)
            inorder.append(node.claim_id)
            _walk(node.right)
            postorder.append(node.claim_id)

        _walk(self.root)
        return inorder, preorder, postorder


# Task 2: Near-Duplicate Claim Detection Using Hashing
def normalize_policy(policy_no):
    return "".join(policy_no.split()).upper()


def find_near_duplicate_claims(claims):
    """Detect claims with same normalized (policy_no, incident_date)."""
    seen = {}
    duplicates = []
    for claim_id, policy_no, incident_date in claims:
        key = (normalize_policy(policy_no), incident_date.strip())
        if key in seen:
            duplicates.append((seen[key], claim_id))
        else:
            seen[key] = claim_id
    return duplicates


# Task 3: Directed Graph for Claim Approval Stages (BFS Shortest Path & DFS Cycle Detection)
def bfs_shortest_stage_path(graph, start, goal):
    if start not in graph or goal not in graph:
        return []
    queue = deque([[start]])
    visited = {start}
    while queue:
        path = queue.popleft()
        node = path[-1]
        if node == goal:
            return path
        for nxt in graph.get(node, []):
            if nxt not in visited:
                visited.add(nxt)
                queue.append(path + [nxt])
    return []


def dfs_has_loop(graph):
    # 0 = unvisited, 1 = visiting (in current recursion stack), 2 = visited
    state = {}

    def _visit(node):
        state[node] = 1
        for nxt in graph.get(node, []):
            nxt_state = state.get(nxt, 0)
            if nxt_state == 1:
                return True
            if nxt_state == 0 and _visit(nxt):
                return True
        state[node] = 2
        return False

    for node in graph:
        if state.get(node, 0) == 0:
            if _visit(node):
                return True
    return False


# Task 4: Longest Run of Consecutive Days With Claims > 100 (Sliding Window)
def longest_spike_run(daily_claims, threshold=100):
    best_len = 0
    left = 0
    for right, count in enumerate(daily_claims):
        if count <= threshold:
            left = right + 1
        else:
            best_len = max(best_len, right - left + 1)
    return best_len


# Task 5: Merge Two Sorted Claim Lists Using Two Pointers
def merge_sorted_claims(list_a, list_b):
    merged = []
    i = j = 0
    while i < len(list_a) and j < len(list_b):
        if list_a[i] <= list_b[j]:
            merged.append(list_a[i])
            i += 1
        else:
            merged.append(list_b[j])
            j += 1
    merged.extend(list_a[i:])
    merged.extend(list_b[j:])
    return merged


def run_all_and_test():
    print("\n=== Task 1: Claim ID BST & Traversals ===")
    bst = ClaimBST()
    for cid in [504, 201, 809, 105, 310, 650, 920]:
        bst.insert(cid)
    ino, pre, post = bst.traversals()
    print("Search 310:", bst.search(310), "| Search 999:", bst.search(999))
    print("Inorder (sorted):", ino)
    print("Preorder        :", pre)
    print("Postorder       :", post)

    print("\n=== Task 2: Near-Duplicate Claim Detection ===")
    claims = [
        ("CLM-1", "pol 1002", "2026-10-10"),
        ("CLM-2", "POL-9999", "2026-10-11"),
        ("CLM-3", "POL1002", "2026-10-10"),
        ("CLM-4", "  pol  1002 ", "2026-10-10"),
    ]
    print("Near-duplicates:", find_near_duplicate_claims(claims))

    print("\n=== Task 3: Approval Stages Graph (BFS & DFS) ===")
    stages = {
        "registration": ["assessment", "fast_track"],
        "assessment": ["surveyor", "settlement"],
        "fast_track": ["settlement"],
        "surveyor": ["settlement"],
        "settlement": [],
    }
    print("Shortest path (registration -> settlement):", bfs_shortest_stage_path(stages, "registration", "settlement"))
    print("Loop detected (clean DAG):", dfs_has_loop(stages))
    stages_with_loop = dict(stages, surveyor=["assessment", "settlement"])
    print("Loop detected (surveyor -> assessment):", dfs_has_loop(stages_with_loop))

    print("\n=== Task 4: Longest Run > 100 Claims (Sliding Window) ===")
    daily = [85, 110, 125, 140, 90, 105, 115, 130, 150, 99]
    print("Daily claims:", daily)
    print("Longest run > 100:", longest_spike_run(daily))

    print("\n=== Task 5: Two-Pointer Merge of Two Sorted Claim Lists ===")
    east = [101, 105, 200, 310]
    west = [102, 105, 250, 400]
    print("Merged:", merge_sorted_claims(east, west))

    print("\n=== Edge-Case Tests (Empty Input & Duplicates) ===")
    empty_bst = ClaimBST()
    assert empty_bst.traversals() == ([], [], [])
    assert empty_bst.search(1) is False
    assert find_near_duplicate_claims([]) == []
    assert longest_spike_run([]) == 0
    assert merge_sorted_claims([], []) == []
    assert merge_sorted_claims([], [1, 1, 2]) == [1, 1, 2]
    assert bfs_shortest_stage_path({}, "registration", "settlement") == []
    # Duplicate insertions in BST do not create extra nodes
    empty_bst.insert(10)
    empty_bst.insert(10)
    assert empty_bst.traversals()[0] == [10]
    print("All empty-input and duplicate-input assertions passed.")


if __name__ == "__main__":
    run_all_and_test()
