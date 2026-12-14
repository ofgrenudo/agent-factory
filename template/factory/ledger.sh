#!/usr/bin/env bash
# One way in and out of the ledgers. Works from any worktree because it finds the main checkout itself.
set -euo pipefail
dir="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/.factory/ledger"
roles="manager senior-dev dev-pragmatist dev-skeptic"
mkdir -p "$dir"

valid() { case " $roles " in *" $1 "*) ;; *) echo "Unknown role: $1 (use: $roles)" >&2; exit 1;; esac; }

case "${1:-}" in
  read)
    valid "${2:-}"; file="$dir/$2.md"
    if [ -s "$file" ]; then cat "$file"; else echo "(no past entries)"; fi
    if [ -f "$file" ] && [ "$(wc -l < "$file")" -gt 200 ]; then echo "WARNING: $2 ledger is over 200 lines, summarize it" >&2; fi
    ;;
  add)
    valid "${2:-}"; entry=$(cat)
    # refuse junk so an empty or half-written entry gets noticed
    for field in Did Outcome Learned Mood; do
      grep -q -- "- $field:" <<<"$entry" || { echo "Rejected: entry is missing '- $field:'" >&2; exit 1; }
    done
    printf '## %s\n%s\n\n' "$(date +%F)" "$(sed '/^[[:space:]]*LEDGER[[:space:]]*$/d' <<<"$entry")" >> "$dir/$2.md"
    echo "Saved to $2 ledger"
    ;;
  check)
    for r in $roles; do
      n=$(grep -c '^## [0-9]' "$dir/$r.md" 2>/dev/null || true)
      echo "$r: ${n:-0} entries"
    done
    ;;
  *) echo "usage: ledger.sh read <role> | add <role> | check" >&2; exit 1;;
esac
