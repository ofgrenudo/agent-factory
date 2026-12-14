# agent-factory

A small software team made of agents. You're the CEO, you talk through GitHub issues.

```bash
./install.sh ~/Developer/my-project
```

Then commit what it added, and in a new session in that project run `/factory <small task>`.

```mermaid
flowchart TD
    CEO([You]) <-->|GitHub issues| M[Manager]
    M -->|plan| S[Senior Dev]
    M -->|issues| D[Developers 1 and 2]
    D -->|PR| S
    S -->|verdict| M
    M -->|merge| G[main]
    M <-->|read and save| L[(Ledgers)]
```

## Needs
- `git`, `jq`, and `gh` signed in
- Claude Code (or T3 Code)
- Branch protection on your default branch: require a PR and passing CI, **not** an approval.
  All agents share your account, which can't approve its own PRs.

## Layout
- `template/` is what gets installed. Edit the roles here.
- `./test.sh` checks the installer, push guard and ledger.

Ledgers live in each project's `.factory/` and are not committed.
