# Complexity Table – Set 2 (Insurance Claims Processing)

| Task | Solution / Pattern | Time Complexity | Space Complexity |
|---|---|---|---|
| **1. Claim ID BST** | Binary Search Tree (`insert`, `search`, traversals) | Search/Insert: O(log n) avg, O(n) worst; Traversals: O(n) | O(n) |
| **2. Near-Duplicate Claims** | Hash Map (`dict` on normalized `(policy, date)`) | O(n) average | O(n) |
| **3. Approval Stages** | Directed Graph (BFS shortest path, DFS cycle check) | O(V + E) | O(V) |
| **4. Claims > 100 Spike Run** | Variable-Size Sliding Window | O(n) | O(1) |
| **5. Merge Regional Lists** | Two-Pointer Merge | O(n + m) | O(n + m) |

## Key Explanations
- **Sorted BST Traversal (Task 1):** **Inorder** traversal (`Left -> Root -> Right`) visits nodes in ascending sorted order.
- **Collision Handling (Task 2):** Keys are normalized as `(uppercase_no_spaces_policy, date)` and stored in a Python `dict`. Python's hash table resolves hash collisions using **open addressing with pseudo-random probing**, comparing full tuple keys on any slot collision.
