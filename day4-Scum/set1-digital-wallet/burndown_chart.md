# Burndown Chart: Digital Wallet

## Burndown
| Day | Completed | Remaining | Ideal |
|---:|---|---:|---:|
| 0 | | 23 | 23.0 |
| 1 | | 23 | 20.7 |
| 2 | | 23 | 18.4 |
| 3 | W4 (2) | 21 | 16.1 |
| 4 | | 21 | 13.8 |
| 5 | W3 (3) | 18 | 11.5 |
| 6 | W1 (5) | 13 | 9.2 |
| 7 | | 13 | 6.9 |
| 8 | W2 (8) | 5 | 4.6 |
| 9 | | 5 | 2.3 |
| 10 | W6 (5) | 0 | 0.0 |

```mermaid
xychart-beta
    title "Sprint burndown (actual and ideal)"
    x-axis "Day" [0,1,2,3,4,5,6,7,8,9,10]
    y-axis "Points remaining" 0 --> 25
    line [23,23,23,21,21,18,13,13,5,5,0]
    line [23,20.7,18.4,16.1,13.8,11.5,9.2,6.9,4.6,2.3,0]
```
**Trend:** the actual line stays above the ideal line for most of the sprint. Work was open in parallel and blocked by test setup, so points closed late. The team finishes on Day 10 with no buffer.
