# Pipeline Mapping: E-Learning

## How automation supports the Definition of Done
Linting enforces coding standards, unit tests catch broken behaviour, and the pipeline runs both on every change and blocks the merge on failure. This makes the DoD consistent and visible. It does not replace code review or acceptance testing.

## Definition of Done mapped to the build pipeline
| Stage | Gate | DoD item |
|---|---|---|
| Build | Compile and lint pass | Code builds cleanly |
| Test | Unit tests and quiz and progress tests pass | Acceptance criteria verified |
| Review | Peer approval and QA sign-off | Code reviewed and tested |
| Merge | Only when all gates are green | Integrated and releasable |
