# Algorithm Explanations – Set 3 (Logistics Network and Delivery Windows)

1. **Hub Codes BST (Height & Sorted Input):**
   - Balanced insertion order `['MAA', 'DEL', 'BLR', 'HYD', 'BOM', 'CCU', 'PNQ']` gave height **4**.
   - Inserting sorted codes `['BLR', 'BOM', 'CCU', 'DEL', 'HYD', 'MAA', 'PNQ']` degenerates the BST into a right-skewed chain of height **6** (`n - 1`), turning search from `O(log n)` into `O(n)`.
2. **Parcel Double-Scan Check:**
   - A hash map (`dict[tracking_id, set[hub_code]]`) checks in **O(1)** average time whether a parcel was already scanned at the same hub.
3. **10-Hub Network (BFS & DFS):**
   - **BFS** guarantees the fewest-hop route (`['DEPOT', 'BLR', 'PNQ', 'BOM']`) in an unweighted graph (`O(V + E)`).
   - **DFS** visits every hub reachable from `DEPOT` (`O(V + E)`).
4. **Best 4-Hour Window:**
   - A fixed **sliding window** (`k = 4`) computes the highest average (**437.50 parcels/hr** during hours `4..7`) in **O(n)** time.
5. **Route Palindrome Check:**
   - Splits the route into uppercase alphanumeric tokens and compares from both ends using **two pointers** in **O(n)** time.
