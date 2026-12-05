#!/usr/bin/env bash
# One setup for the shared skills: check every skill folder, then link them
# into ~/.claude/skills, ~/.agents/skills and .kiro/skills (via `ws link-skills`).
#
#   _shared/skills/setup-skills.sh            check + link
#   _shared/skills/setup-skills.sh check      check only
#   _shared/skills/setup-skills.sh upstream   list upstream changes since each vendored pin (needs gh)
#
# Vendored skills are the folders with a SOURCE.md whose "Source:" line is a
# GitHub tree URL pinned to a commit. Updating one is a manual review: see VENDORED.md.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ws_root="$(cd "$here/../.." && pwd -P)"
mode="${1:-all}"

check() {
  local bad=0 dir name fm
  for dir in "$here"/*/; do
    dir="${dir%/}"; name="$(basename "$dir")"
    [[ -f "$dir/SKILL.md" ]] || continue
    fm="$(awk 'NR==1 && /^---$/ {f=1; next} f && /^---$/ {exit} f' "$dir/SKILL.md")"
    if ! grep -qx "name: $name" <<<"$fm"; then
      echo "FAIL $name: frontmatter name does not match the folder"; bad=1
    fi
    if ! grep -q '^description:' <<<"$fm"; then
      echo "FAIL $name: no description"; bad=1
    fi
    if grep -E '^allowed-tools:.*\b(Bash|Write|Edit|Workflow)\b' <<<"$fm" >/dev/null; then
      echo "FAIL $name: allowed-tools pre-approves a write or run tool"; bad=1
    fi
    if [[ -f "$dir/SOURCE.md" ]] && grep -q '^Source: https://github.com/' "$dir/SOURCE.md"; then
      if [[ ! -f "$dir/LICENSE" ]]; then echo "FAIL $name: vendored without LICENSE"; bad=1; fi
      if ! grep -qi "unmodified" "$dir/SOURCE.md" && ! grep -q "Workspace rules" "$dir/SKILL.md"; then
        echo "FAIL $name: vendored without a Workspace rules section"; bad=1
      fi
    fi
  done
  if [[ $bad -eq 0 ]]; then echo "check ok: $(ls -d "$here"/*/SKILL.md | wc -l | tr -d ' ') skills"; fi
  return $bad
}

upstream() {
  command -v gh >/dev/null || { echo "gh is required for upstream"; return 1; }
  local src url repo sha path changed
  for src in "$here"/*/SOURCE.md; do
    url="$(sed -n 's/^Source: //p' "$src" | head -1)"
    [[ "$url" =~ ^https://github.com/([^/]+/[^/]+)/tree/([0-9a-f]{40})/(.+)$ ]] || continue
    repo="${BASH_REMATCH[1]}"; sha="${BASH_REMATCH[2]}"; path="${BASH_REMATCH[3]}"
    changed="$(gh api "repos/$repo/compare/$sha...HEAD" --jq '.files[].filename' 2>/dev/null \
      | grep -c "^$path/" || true)"
    printf '%-42s %s files changed upstream since %s\n' "$(basename "$(dirname "$src")")" "$changed" "${sha:0:12}"
  done
}

case "$mode" in
  check) check ;;
  upstream) upstream ;;
  all) check && "$ws_root/bin/link-skills" ;;
  *) echo "usage: $0 [check|upstream]"; exit 2 ;;
esac
