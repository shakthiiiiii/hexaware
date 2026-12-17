# Sprint Backlog: Airline Check-in

## Capacity and commitment
6 members × 8 days × 0.70 = **33.6 person-days**.

Capacity does not convert directly into points. Assuming the team's usual rate is about 1.2 person-days per point, 33.6 / 1.2 = 28. We commit **26 points**, leaving a small buffer.

## Sprint Goal and Definition of Ready
**Sprint Goal:** A passenger can find their booking, confirm details, pick a seat and get a boarding pass online.

DoR: (A) acceptance criteria written, (B) estimated, (C) dependencies known and available, (D) test data ready, (E) fits in one sprint.

| ID | Story | Pts | A | B | C | D | E | Acceptance criteria |
|---|---|---:|---|---|---|---|---|---|
| C1 | Find booking | 5 | ✓ | ✓ | ✓ | ✓ | ✓ | Valid PNR and surname open the booking; wrong details show an error |
| C2 | Confirm passenger details | 3 | ✓ | ✓ | ✓ | ✓ | ✓ | Mandatory fields are validated |
| C3 | Select a seat | 8 | ✓ | ✓ | ✓ | ✓ | ✓ | Free seats selectable; taken seats locked |
| C4 | Paid seat upgrade | 5 | ✓ | ✓ | ✓ at planning | ✓ | ✓ | Successful payment updates the seat; failure keeps the old one |
| C5 | Boarding pass | 5 | ✓ | ✓ | ✓ | ✓ | ✓ | PDF with QR code matches the booking |

## Refinement: next sprint's top five
The top story, "Manage baggage" (13 points), is too large, so it is split:

| Original | New stories | Estimate |
|---|---|---:|
| Manage baggage (13) | N1a View baggage allowance | 3 |
| | N1b Buy extra baggage | 5 |

The new total is 8 rather than 13 because the split removed unclear scope: oversized items are now a separate, later story.

Top five: N1a (3), N1b (5), N2 Group check-in (8), N3 Meal preference (3), N4 Add boarding pass to phone wallet (5).
