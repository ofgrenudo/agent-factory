#!/usr/bin/env bash
# Installs into a throwaway repo and pokes at the parts that can break.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp"; git init -q; git symbolic-ref HEAD refs/heads/main
git -c user.email=t@t -c user.name=t commit -q --allow-empty -m init

bash "$here/install.sh" >/dev/null
bash "$here/install.sh" >/dev/null   # twice on purpose
# piped like curl | bash, from a subfolder (downloads the templates from GitHub)
(mkdir -p sub/dir && cd sub/dir && bash < "$here/install.sh" >/dev/null)
[ ! -e sub/dir/AGENTS.md ]
[ "$(grep -c factory:rules AGENTS.md)" = 1 ]
[ "$(jq '.hooks.PreToolUse | length' .claude/settings.json)" = 1 ]
git check-ignore -q .factory/ledger/manager.md

push() { echo "{\"tool_input\":{\"command\":\"$1\"}}" | .claude/hooks/no-main-push.sh >/dev/null 2>&1; }
if push "git push origin main"; then echo "should have failed: line $LINENO" >&2; exit 1; fi
if push "git push"; then echo "should have failed: line $LINENO" >&2; exit 1; fi
if push "git push -u origin HEAD"; then echo "should have failed: line $LINENO" >&2; exit 1; fi
push "git push origin feature/1-x"

printf -- '- Did: a\n- Outcome: b\n- Learned: c\n- Mood: d\n' | bash factory/ledger.sh add dev-skeptic >/dev/null
if (echo junk | bash factory/ledger.sh add manager 2>/dev/null); then echo "should have failed: line $LINENO" >&2; exit 1; fi
bash factory/ledger.sh read dev-skeptic | grep -q 'Did: a'
echo "All good"
