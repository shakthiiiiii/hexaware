# Burndown Chart: Airline Check-in

## Burndown (sample data)
| Day | Completed | Remaining | Ideal |
|---:|---|---:|---:|
| 0 |  | 26 | 26.0 |
| 1 |  | 26 | 22.75 |
| 2 | C2 | 23 | 19.5 |
| 3 |  | 23 | 16.25 |
| 4 | C1 | 18 | 13.0 |
| 5 |  | 18 | 9.75 |
| 6 | C3 | 10 | 6.5 |
| 7 |  | 10 | 3.25 |
| 8 | C5 | 5 | 0.0 |

```mermaid
xychart-beta
    title "Airline check-in"
    x-axis "Day" [0, 1, 2, 3, 4, 5, 6, 7, 8]
    y-axis "Points remaining" 0 --> 28
    line [26, 26, 23, 23, 18, 18, 10, 10, 5]
    line [26.0, 22.75, 19.5, 16.25, 13.0, 9.75, 6.5, 3.25, 0.0]
```
**Trend:** work closes late against the ideal line, and C4 (5 points) stays open because it could not be verified against the sandbox.
