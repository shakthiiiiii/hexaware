# Why Customer Activity Logs Fit MongoDB Better Than SQL Server – Set 2

1. **Capped Collections (Automatic Rotation):** MongoDB capped collections automatically overwrite the oldest log entries once the size/document limit is reached, avoiding manual SQL archival/purge jobs.
2. **Flexible Event Payloads:** Login, transfer, and device-change events carry different metadata fields (`ip_address`, `device`, `beneficiary`, etc.), which fit JSON documents naturally without altering table schemas.
3. **High-Throughput Appends:** Activity logs are append-only and rarely need multi-table joins or ACID foreign-key checks, making MongoDB's document inserts faster and easier to scale horizontally.
