# Burndown Chart: E-Learning

## Burndown (sample data)
| Day | Completed | Remaining | Ideal |
|---:|---|---:|---:|
| 0 |  | 30 | 30.0 |
| 1 |  | 30 | 27.0 |
| 2 |  | 30 | 24.0 |
| 3 |  | 30 | 21.0 |
| 4 | L1 | 22 | 18.0 |
| 5 |  | 22 | 15.0 |
| 6 |  | 22 | 12.0 |
| 7 | L2 | 14 | 9.0 |
| 8 | L5, L6 | 10 | 6.0 |
| 9 |  | 10 | 3.0 |
| 10 | L7 | 5 | 0.0 |

```mermaid
xychart-beta
    title "E-learning"
    x-axis "Day" [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    y-axis "Points remaining" 0 --> 32
    line [30, 30, 30, 30, 22, 22, 22, 14, 10, 10, 5]
    line [30.0, 27.0, 24.0, 21.0, 18.0, 15.0, 12.0, 9.0, 6.0, 3.0, 0.0]
```
**Trend:** the line stays flat while stories are open in parallel and ends at 5 points because L3 is unfinished. L4 was swapped for L7 on Day 6, so scope stays 30.

## Velocity check
30 committed - 5 remaining = **25 points**.
