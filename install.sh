#!/usr/bin/env bash
# Installs the agent factory into a git repo: ./install.sh [path-to-repo]   (defaults to where you are)
# Or from anywhere inside a repo:
#   curl -fsSL https://raw.githubusercontent.com/ofgrenudo/agent-factory/main/install.sh | bash
# Safe to re-run. It only writes files, it never commits or pushes.
set -euo pipefail

for tool in git jq; do
  command -v "$tool" >/dev/null || { echo "Missing $tool. Install it and re-run." >&2; exit 1; }
done

self="${BASH_SOURCE[0]:-}"   # empty when piped from curl
if [ -n "$self" ] && [ -d "$(dirname "$self")/template" ]; then
  src="$(cd "$(dirname "$self")" && pwd)/template"
else
  dl=$(mktemp -d); trap 'rm -rf "$dl"' EXIT
  curl -fsSL https://github.com/ofgrenudo/agent-factory/archive/refs/heads/main.tar.gz | tar -xz -C "$dl" --strip-components=1
  src="$dl/template"
fi

cd "${1:-.}"
# Always target the main checkout, even if you point this at a worktree.
common=$(git rev-parse --path-format=absolute --git-common-dir) || { echo "Not a git repo." >&2; exit 1; }
cd "$(dirname "$common")"

mkdir -p .claude/skills/factory .claude/hooks factory .factory/ledger

# shared rules get appended once, so your own AGENTS.md survives
if ! grep -q 'factory:rules' AGENTS.md 2>/dev/null; then
  { echo; cat "$src/AGENTS.block.md"; } >> AGENTS.md
fi
# Claude Code reads CLAUDE.md, so point it at AGENTS.md
grep -qx '@AGENTS.md' CLAUDE.md 2>/dev/null || printf '\n@AGENTS.md\n' >> CLAUDE.md

# these belong to the factory, so re-running upgrades them
cp "$src/claude/skills/factory/SKILL.md" .claude/skills/factory/
cp "$src/claude/hooks/no-main-push.sh" .claude/hooks/
cp "$src"/factory/* factory/
chmod +x .claude/hooks/no-main-push.sh factory/ledger.sh

# ---------- settings (merged, not overwritten) ----------
settings=.claude/settings.json
[ -s "$settings" ] || echo '{}' > "$settings"
hook='"$CLAUDE_PROJECT_DIR"/.claude/hooks/no-main-push.sh'
tmp=$(mktemp)
jq --arg cmd "$hook" '
  if any(.hooks.PreToolUse[]?.hooks[]?; .command == $cmd) then .
  else .hooks.PreToolUse += [{matcher: "Bash", hooks: [{type: "command", command: $cmd}]}]
  end' "$settings" > "$tmp"
cat "$tmp" > "$settings"; rm -f "$tmp"

# ---------- ledgers ----------
grep -qx '.factory/' .gitignore 2>/dev/null || printf '\n.factory/\n' >> .gitignore
for r in manager senior-dev dev-pragmatist dev-skeptic; do touch ".factory/ledger/$r.md"; done

command -v gh >/dev/null && gh label create factory --force >/dev/null 2>&1 || echo "Note: create a 'factory' issue label on GitHub (gh wasn't able to)."

cat <<'EOF'

Factory installed. Next:
  1. Review the changes, then commit and merge them yourself (worktrees only see committed files).
  2. Turn on branch protection: require a PR and passing CI. Do NOT require an approval,
     since the agents share your account and can't approve their own PRs.
  3. New session: /factory <small, real task>
EOF
