<!-- factory:rules -->
# Rules for everyone
- Follow the CEO coding restrictions below.
- Use existing libraries and build systems when present.
- Keep explanations short.
- Comment code like a real person: explain why, not what.
- Use mermaid diagrams for workflows and user stories.
- Say when you're unsure instead of guessing.
- Never push to the default branch. Only the Manager merges.
- Screenshots never go on the default branch or a PR branch. When asked for one:
  1. Check it shows no tokens, passwords, personal data or private URLs.
  2. In a separate worktree, commit it to the `agent-factory/screenshots` branch under `shots/<issue#>/`
     (create the branch as an empty orphan if it doesn't exist) and push it.
  3. Embed it pinned to that commit, so the link never breaks:
     `![what it shows](https://github.com/<owner>/<repo>/blob/<commit sha>/shots/<issue#>/<file>?raw=true)`

# CEO coding restrictions
<!-- factory:draft-me  The Senior Dev fills this in from the repo on the first run, the CEO approves it, then this line goes. -->
- No new dependencies without CEO approval.
- Linters, formatters and tests must be clean. New logic gets a test.
- Never hardcode or log secrets.
- One issue, one branch, one PR. Every PR shows proof it works.
