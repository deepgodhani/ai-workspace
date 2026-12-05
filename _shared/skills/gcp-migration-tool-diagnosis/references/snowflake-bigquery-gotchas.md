# Snowflake to BigQuery gotchas

Checked against Google's docs on 2026-12-05; re-check limits against current docs before citing one.

1. Parquet unloads drop `TIMESTAMP_TZ` / `TIMESTAMP_LTZ`: convert to UTC `TIMESTAMP` (offset in its own column) or use CSV.
2. One DTS Snowflake transfer covers one database and one schema: one config per schema.
3. DTS incremental transfers need change tracking on every source table (tier 1 in the source-change policy), unique primary keys for upsert, and do not apply schema changes; `CREATE OR REPLACE TABLE` or `CLONE` on the source forces a full sync.
4. Zero-scale `NUMBER` up to precision 38 maps to `INT64`: check `MAX(ABS(col))` against the range; use `NUMERIC` / `BIGNUMERIC` where it overflows.
5. The DTS staging bucket must not have hierarchical namespace enabled.
6. BQMS validation: target dataset, results dataset, staging bucket and run location in one location; BigQuery table names are case-sensitive.
7. Snowflake upper-cases unquoted identifiers: one naming rule for BigQuery, applied in translated SQL too.
8. Decide per column how `VARIANT`, `OBJECT`, `ARRAY` land: `JSON` or typed `STRUCT` / `ARRAY`.
9. BQMS translation output is unvalidated: dry-run every statement and compare golden query results.
10. Replace Jinja or macro syntax before translation and restore it after.
11. Streams, tasks, dynamic tables (materialized views are the suggested match), Snowpipe, non-SQL procedures and the role hierarchy each need an explicit design.
12. Key-pair auth for the Snowflake service user; single-factor password sign-in is being retired.
13. Keep Snowflake, the staging bucket and the BigQuery datasets in matching regions.
