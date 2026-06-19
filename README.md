# conventions

The canonical home for the **house conventions** standard, plus the skills and hook that let
Claude *and* Codex apply it to a project and keep it current over time.

This repo is three things at once:

- **The source of truth** — [`CONVENTIONS.md`](CONVENTIONS.md), version-stamped, the single
  canonical copy. Everything else references it; nothing duplicates it.
- **The `conventions` plugin** — one skill + a session-start hook (below).
- **The repeatable upstream** — projects pin this repo as their `conventions-source` and check
  it for newer versions.

## The skill + the trigger

One skill, one trigger:

| Component | What it does |
|-----------|--------------|
| `conventions:apply` (skill) | The single entry point. Assesses where the repo stands (not adopted / in sync / behind / drifted / ahead), then **proposes and, on consent, acts** — onboard a new or existing repo, upgrade, reconcile drift in either direction, or just report. **Read-only by default** (`--check` forces pure read-only); never writes without surfacing the diff. No full-codebase scan. |
| `hooks/session-start.sh` (trigger) | Cheap, offline, deterministic. On repo open it compares the project's pinned `conventions-version` against the installed standard and **maintains `.conventions/UPGRADE.md`** — writing it (version delta + the CHANGELOG "why") when behind, removing it when in sync. `AGENTS.md` tells the agent to read that marker and offer `conventions:apply`. The marker is a durable file handoff; the hook never relies on the model acting on passive stdout. |

## How a project tracks the standard

`conventions:apply` vendors the standard into the project's **managed zone**, `.conventions/`, and pins it
in `.conventions/CONVENTIONS.md` frontmatter:

```yaml
---
conventions-version: 3                                          # the version this copy is
conventions-source: https://github.com/vdhanaraj/conventions.git   # canonical (recommended)
---
```

`conventions-version` is compared as an integer; `conventions-source` tells the skill where upstream
lives. It recommends the canonical git repo, but it can be any git URL — your own fork, public or private
(`gh`/git credentials handle auth) — or a local clone path for offline use. The standard repo is tagged
`vN` to match the stamp.

> **Layout:** in a consuming project, `.conventions/` is the managed zone — the vendored `CONVENTIONS.md`,
> the `*.base.*` configs, and the gitignored `UPGRADE.md` marker. The project root holds the project's own
> `ARCHITECTURE.md`. (This home repo keeps `CONVENTIONS.md` at root — here it *is* the soul.)

## Install

Install the plugin from the repo-local marketplace (no raw symlinking):

- **Claude Code** — [`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json)
- **Codex** — [`.codex-plugin/plugin.json`](.codex-plugin/plugin.json) /
  [`.agents/plugins/marketplace.json`](.agents/plugins/marketplace.json)

Installing the plugin wires the skills (`conventions:*`) and the session-start hook on both
tools. For a team, host this repo internally and register it as a shared marketplace.

## Design rationale

The full design and the decisions behind it live in `_local/PROPOSAL.md` (gitignored kickoff
scratch). The durable subset migrates into this README and `CONVENTIONS.md`.

## Dependencies

Effectively none. The engine is `git` + the agent + a few lines of POSIX `sh`. Config defaults
are vendored files, not packages. A *scaffolded app* will pull its own UI/runtime deps — that's
app-level and separate from this plugin's (dependency-free) surface.
