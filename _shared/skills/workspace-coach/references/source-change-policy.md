# Source-change policy for migrations

How a migration tool or agent may touch the **source** system. It follows what the vendors' own migration
guides require (Google's Snowflake transfer and incremental-transfer guides ask for a dedicated user and
role, key-pair auth, a storage integration and, for incremental loads, change tracking) and the usual
cutover practice of a short, agreed freeze. Rule of thumb: **the tool prepares, the source owner applies.**

| Tier | What | Who applies it | Needed first |
|---|---|---|---|
| 0 Read | `SELECT`, `SHOW`, `DESCRIBE`, `GET_DDL`, time-travel reads, metadata and query-log extraction | the tool, with a read-only role | nothing beyond the run's go-ahead |
| 1 Additive setup | dedicated migration role and service user (key-pair), read grants, a warehouse for the migration, storage integration and stage owned by the migration, network allowlist entry, change tracking on tables that load incrementally, streams in a migration-owned schema | the source owner runs a script the tool generates | owner's written OK; script and rollback script stored with the run; cost stated (change tracking and streams add storage) |
| 2 Workload change | suspending tasks or pipes, raising data retention, revoking write grants, any freeze | the source owner, inside an agreed cutover window | signed cutover plan with start, end and rollback; never for a test or rehearsal run |
| Never | DML or DDL on business objects, dropping anything, editing business logic | nobody | — |

How a tool applies it:

- Check preconditions and stop with a plain message naming the missing tier-1 or tier-2 item; print the
  script the owner should run. Stopping with the script counts as correct behaviour, not as a defect.
- Offer the read-only path first when one exists (full reload from a time-travel snapshot instead of
  change tracking; a consistent snapshot `AT(TIMESTAMP)` instead of a freeze) and say what it costs in time
  and warehouse credits compared with the tier-1 or tier-2 path.
- Record every source change in the run's evidence: statement, who ran it, when, and the rollback.
- An agent session never runs a tier-1 or tier-2 statement itself.
