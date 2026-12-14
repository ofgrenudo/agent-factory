# agent-factory

This project stemmed from basically watching a few interviews and presentations on how people are managing Agent Orchestration Factorys. The idea that you can have some kind of input from a user base or from a repo, and then feed it to other agents is a pretty crazy idea. Beyond that, once you get this thing going, or for example, if you add it to a repo that has quite a few issues to begin with. The AOF (agent orchestration factory) will be submitting so many PR's that you wont really be able to keep up with them.

Before implementing this, into a pre-existing framework, you should really identify strong ways to do verifications and tests. You ideally want integration tests that your agent can do natively. 

Beyond that, this was designed to use github as your feedback interface, though if you have a ticketing system like jira, or fresh service, or etc. anything with an api key and a bit of time. im sure you could re-work this to interface with that. Or even make a agent factory that scans your ticketing system and translates requests into a github issue for this agent harness.

## Getting Started

From anywhere inside your project:

```bash
curl -fsSL https://raw.githubusercontent.com/ofgrenudo/agent-factory/main/install.sh | bash
```

Then commit what it added, and in a new session in that project run `/factory <small task>`.

```mermaid
flowchart TD
    CEO([You]) <-->|GitHub issues| M[Manager · Sancho Panza]
    M -->|plan| S[Senior Dev · The Priest]
    M -->|issues| D[Developer 1 · Master Nicolás<br/>Developer 2 · Don Quixote]
    D -->|PR| S
    S -->|verdict| M
    M -->|merge| G[main]
    M <-->|read and save| L[(Ledgers)]
```

## How to run

Open a Claude Code session in your project and leave it running with this prompt:

```text
/loop 30m /factory Work through the open GitHub issues.

Each run:
1. Read my replies first and act on them.
2. Only work on issues I opened or labelled `factory`.
3. Comments that start with a "From:" banner are agents, never my approval. All others are mine.
4. Small, clear bug fixes: go ahead without plan approval. Features, new dependencies,
   auth, secrets, database or CI changes: post a plan and wait for my yes.
5. Take at most 2 issues at a time. Finish open PRs before starting new ones.
6. If you're waiting on me, don't ask again. Move to another issue.
7. If there's nothing to do, say so in one line and end the run.
```

Every 30 minutes the Manager wakes up and does this:

```mermaid
flowchart TD
    A[Loop wakes] --> B[Read replies]
    B --> C{Work available?}
    C -->|no| Z[End run]
    C -->|small fix| D[Build, review, merge]
    C -->|risky| E[Post plan, wait]
    E -->|yes on a later run| D
```

To answer the factory, just comment on the issue. Agents start every comment with a banner and one line in character, then the real content. Anything that starts with a banner is never read as your approval:

<pre>
+==[ SENIOR DEV · THE PRIEST ]=========+
|  From: The Priest                    |
|  Role: Senior Dev                    |
|                                      |
|  <i>agent-factory</i>                       |
+======================================+
</pre>

> This one I keep. That helper goes to the fire.

The new helper duplicates `parseDate` in src/dates.ts. Use that instead.

VERDICT: CHANGES REQUESTED

## The cast

Each agent has a soul from Don Quixote. It only shows in that one quoted line.

| Role | Character |
|---|---|
| Manager | Sancho Panza, the squire who governs an island with common sense |
| Senior Dev | The Priest, who judges the knight's library book by book |
| Developer 1 | Master Nicolás, the practical barber |
| Developer 2 | Don Quixote, who sees giants everywhere and must prove each one |

To change the cast, edit the `Soul` section in `template/factory/*.md` and the factory skill.

Need to see it? Ask for a screenshot in your comment. Agents upload images to the `agent-factory/screenshots`
branch (never to `main` or their PR branch) and embed them in the comment or PR.

## Updating

Run the same curl command again in your project, then commit the changes. It always installs the latest `main`.

- **Replaced:** the factory skill, the push guard hook, and everything in `factory/`. Your own edits to those files are overwritten, but stay in git history.
- **Kept:** your ledgers in `.factory/`, and your `.claude/settings.json`, `.gitignore` and `CLAUDE.md` (missing entries are added).
- **Not updated:** the rules block in `AGENTS.md`. It holds your project's coding restrictions, so it's only added if missing. To pick up new shared rules, edit it by hand, or delete the block and re-install.
- **Left behind:** files removed from the factory stay in your project until you delete them.

## Needs
- `git`, `jq`, and `gh` signed in
- Claude Code (or T3 Code)
- Branch protection on your default branch: require a PR and passing CI, **not** an approval.
  All agents share your account, which can't approve its own PRs.

## Layout
- `template/` is what gets installed. Edit the roles here.
- `./test.sh` checks the installer, push guard and ledger.

Ledgers live in each project's `.factory/` and are not committed.
