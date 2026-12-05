# Google-managed MCP servers for a migration workspace

Three remote servers run by Google, reached with your own `gcloud` login. Nothing is hosted here and no
secret is stored: `headers.sh` prints a one-hour token on each connection.

| Server | Endpoint | Use | Cost |
|---|---|---|---|
| `bqms` | `https://bigquerymigration.googleapis.com/mcp` | Translate SQL to BigQuery (`translate_query`, `translate_batch_queries`, `explain_translation`, DDL suggestions, lineage) | translation is free; needs a billing-enabled project |
| `bigquery` | `https://bigquery.googleapis.com/mcp` | List datasets and tables, read schemas, run SQL | queries are billed; `execute_sql` can write |
| `google-docs` | `https://developerknowledge.googleapis.com/mcp` | Search current Google developer docs | free; the Developer Knowledge API must be enabled on the project |

## Set up

1. `gcloud auth login`, then `gcloud config set project <a non-production project>` (or export
   `GCP_MCP_PROJECT`).
2. On that project: enable `bigquerymigration.googleapis.com`, `bigquery.googleapis.com` and, for
   `google-docs`, `developerknowledge.googleapis.com`. Roles: `roles/mcp.toolUser`,
   `roles/bigquerymigration.editor`, BigQuery read roles as needed.
3. Copy `mcp.example.json` to `.mcp.json` at the workspace root.
4. Start Claude Code at the workspace root and approve the project MCP servers when asked. Read
   `headers.sh` first: Claude Code runs it.
   The helper path in `.mcp.json` is relative (`./tools/gcp-mcp/headers.sh`): it runs from the workspace
   root. If a server reports an OAuth or "dynamic client registration" error, the helper did not run:
   check the path, then restart the session.
5. Prove it with a real call, not the tool list: ask for a translation of
   `SELECT IFF(a > 0, 'y', 'n') FROM t` from Snowflake.

## Rules

- A non-production project only. An agent asks before every billed or writing call; add
  `"mcp__bigquery__execute_sql"` to `permissions.ask` in `.claude/settings.json`.
- BQMS output is unvalidated: dry-run every translated statement.
- Dialect names are written `Snowflake`, `BigQuery` (not upper case); the location is `us` or `eu`.
- `orch` children get these servers only with `--full`. Kiro and Codex need their own MCP entries.
