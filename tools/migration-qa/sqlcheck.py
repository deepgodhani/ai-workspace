"""Offline check of source-dialect SQL before and after translation.

Usage: uv run --project tools/migration-qa python tools/migration-qa/sqlcheck.py FILE... [--read snowflake] [--write bigquery] [--show]

For each statement: does it parse in the source dialect, which tables does it read, and does SQLGlot's own
transpile to the target parse back in the target dialect. Exit code 1 if any statement fails.
SQLGlot is a static check; it does not replace a BigQuery dry-run or the BQMS translator.
"""
import argparse
import sys

import sqlglot
from sqlglot import exp
from sqlglot.errors import SqlglotError


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("--read", default="snowflake")
    ap.add_argument("--write", default="bigquery")
    ap.add_argument("--show", action="store_true", help="print the transpiled SQL")
    a = ap.parse_args()
    bad = 0
    for path in a.files:
        text = open(path, encoding="utf-8").read()
        try:
            stmts = [s for s in sqlglot.parse(text, read=a.read) if s is not None]
        except SqlglotError as e:
            print(f"{path}: PARSE FAIL ({a.read}): {str(e).splitlines()[0]}")
            bad += 1
            continue
        for i, s in enumerate(stmts, 1):
            tables = sorted({t.sql(dialect=a.read) for t in s.find_all(exp.Table)})
            try:
                out = s.sql(dialect=a.write, unsupported_level=sqlglot.ErrorLevel.RAISE)
                sqlglot.parse_one(out, read=a.write)
                status = "ok"
            except SqlglotError as e:
                out, status = "", "TRANSPILE FAIL: " + str(e).splitlines()[0]
                bad += 1
            print(f"{path}#{i}: {s.key.upper()} {status}; reads {', '.join(tables) or '-'}")
            if a.show and out:
                print(out + ";")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
