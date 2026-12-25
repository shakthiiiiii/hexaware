# Decision Table – Set 1 (E-Commerce Catalogue and Traffic Analysis)

| Problem | Data Structure / Pattern | Reason |
|---|---|---|
| **1. Category Browsing** | Binary Search Tree (BST) | Supports `insert`, `search` in O(log n) average time, and sorted browsing via **inorder** traversal. |
| **2. Instant SKU Lookup** | Hash Table (Chaining) vs. `dict` | Provides O(1) average lookup; Python's C-implemented `dict` took **0.95 ms** vs **261.48 ms** for 10,000 lookups across 100,000 SKUs. |
| **3. Microservice Deployment** | Directed Graph + Kahn's BFS (Topological Sort) | Produces a valid dependency order in O(V + E) time and detects circular dependencies when `len(order) != V`. |
| **4. Peak 3-Hour Traffic** | Fixed-Size Sliding Window (`k = 180` mins) | Updates the window sum in O(1) per minute (`O(n)` total) instead of recomputing 180 sums each step (`O(n·k)`). |
| **5. Gift-Card Pair Sum** | Two Pointers (`left`, `right`) | Finds all matching pairs on a sorted list in **O(n)** time and **O(1)** extra space instead of O(n²). |
