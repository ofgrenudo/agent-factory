#!/usr/bin/env bash
# Exit 2 rejects the tool call and shows the agent why.
# shortcut: regex on the command text, not a git parser. GitHub branch protection is the real guard.
cmd=$(jq -r '.tool_input.command // empty')
grep -q 'git push' <<<"$cmd" || exit 0

default=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
protected="main|master${default:+|${default#origin/}}"
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)

block() { echo "Blocked: never push to the default branch. Push a feature branch and open a PR." >&2; exit 2; }

# named outright: git push origin main, HEAD:main, +main
grep -qE "git push.*([[:space:]:+])($protected)([[:space:];&|]|\$)" <<<"$cmd" && block
# bare push (or HEAD) while sitting on it
if grep -qE "^($protected)\$" <<<"$branch"; then
  grep -qE 'git push( -u| --set-upstream)?( [[:alnum:]_-]+)?( HEAD)?[[:space:]]*($|[;&|])' <<<"$cmd" && block
fi
exit 0
