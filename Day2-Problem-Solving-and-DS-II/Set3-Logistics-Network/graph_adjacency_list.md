# Graph Adjacency List & Diagram – Set 3 (Logistics Network)

## Adjacency List (Central Depot + 10 Hubs)

```text
DEPOT -> MAA, BLR, HYD
MAA   -> DEPOT, CCU
BLR   -> DEPOT, COK, PNQ
HYD   -> DEPOT, NAG, DEL
CCU   -> MAA, GAU
COK   -> BLR
PNQ   -> BLR, BOM
BOM   -> PNQ, DEL
NAG   -> HYD
DEL   -> HYD, BOM
GAU   -> CCU
```

## Network Diagram

```mermaid
graph LR
    DEPOT --- MAA
    DEPOT --- BLR
    DEPOT --- HYD
    MAA --- CCU
    CCU --- GAU
    BLR --- COK
    BLR --- PNQ
    PNQ --- BOM
    HYD --- NAG
    HYD --- DEL
    DEL --- BOM
```
