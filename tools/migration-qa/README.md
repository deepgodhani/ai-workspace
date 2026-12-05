# migration-qa

Offline SQL checks for migration work, built on SQLGlot (MIT). No network, no credentials.

```bash
uv sync --project tools/migration-qa
uv run --project tools/migration-qa python tools/migration-qa/sqlcheck.py path/to/*.sql --show
```

`sqlcheck.py` reports, per statement: parses in the source dialect or not, tables read, and whether
SQLGlot's transpile parses back in the target dialect. Use it as the cheap first gate; the real gates are a
BigQuery dry-run and the BQMS translator (`tools/gcp-mcp`).

Live source-versus-target validation: Google's Data Validation Tool, `uv sync --project tools/migration-qa
--extra dvt`, or the BQMS validation service through the skill `bigquery-migration-validator`.
