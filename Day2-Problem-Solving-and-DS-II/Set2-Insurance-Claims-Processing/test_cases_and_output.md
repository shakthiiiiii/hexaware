# Test Cases & Sample Output – Set 2 (Insurance Claims Processing)

## Edge-Case Test Cases Covered in `set2_insurance_claims.py`
- **Empty Input:**
  - Empty `ClaimBST` → `traversals()` returns `([], [], [])`, `search(1)` returns `False`.
  - Empty claims list → `find_near_duplicate_claims([])` returns `[]`.
  - Empty daily counts → `longest_spike_run([])` returns `0`.
  - Empty regional lists → `merge_sorted_claims([], [])` returns `[]`, and `merge_sorted_claims([], [1, 1, 2])` returns `[1, 1, 2]`.
  - Empty graph → `bfs_shortest_stage_path({}, "registration", "settlement")` returns `[]`.
- **Duplicate Input:**
  - Inserting duplicate claim ID `10` twice into `ClaimBST` stores only one `[10]`.
  - Near-duplicate claims differing only in case/spacing (`"pol 1002"`, `"POL1002"`, `"  pol  1002 "`) are flagged as duplicates.

## Execution Output

```text
=== Task 1: Claim ID BST & Traversals ===
Search 310: True | Search 999: False
Inorder (sorted): [105, 201, 310, 504, 650, 809, 920]
Preorder        : [504, 201, 105, 310, 809, 650, 920]
Postorder       : [105, 310, 201, 650, 920, 809, 504]

=== Task 2: Near-Duplicate Claim Detection ===
Near-duplicates: [('CLM-1', 'CLM-3'), ('CLM-1', 'CLM-4')]

=== Task 3: Approval Stages Graph (BFS & DFS) ===
Shortest path (registration -> settlement): ['registration', 'assessment', 'settlement']
Loop detected (clean DAG): False
Loop detected (surveyor -> assessment): True

=== Task 4: Longest Run > 100 Claims (Sliding Window) ===
Daily claims: [85, 110, 125, 140, 90, 105, 115, 130, 150, 99]
Longest run > 100: 4

=== Task 5: Two-Pointer Merge of Two Sorted Claim Lists ===
Merged: [101, 102, 105, 105, 200, 250, 310, 400]

=== Edge-Case Tests (Empty Input & Duplicates) ===
All empty-input and duplicate-input assertions passed.
```
