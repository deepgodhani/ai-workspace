#!/usr/bin/env bash
# Prints the HTTP headers for Google-managed MCP servers as one JSON object.
# Claude Code runs this on every connection (`headersHelper` in .mcp.json).
# It holds no secret: the short-lived token comes from your own gcloud login.
# Project: $GCP_MCP_PROJECT if set, else the active gcloud project.
set -euo pipefail
token="$(gcloud auth print-access-token 2>/dev/null)" || { echo "gcloud is not logged in: run 'gcloud auth login'" >&2; exit 1; }
project="${GCP_MCP_PROJECT:-$(gcloud config get-value project 2>/dev/null)}"
[ -n "$project" ] || { echo "no project: set GCP_MCP_PROJECT or run 'gcloud config set project <id>'" >&2; exit 1; }
printf '{"Authorization":"Bearer %s","x-goog-user-project":"%s"}\n' "$token" "$project"
