# Pipeline Mapping: Digital Wallet

## Definition of Done in the pipeline
| Stage | Gate | DoD item |
|---|---|---|
| Build | Compile and static analysis pass | Code builds cleanly |
| Test | Unit and payment integration tests pass | Acceptance criteria verified |
| Review | One peer approval, QA sign-off | Code reviewed and tested |
| Merge | Allowed only when all gates are green | Integrated and ready to release |

A failure at any stage blocks the merge. Automated checks cover the repeatable DoD items; review and QA sign-off remain human decisions.
