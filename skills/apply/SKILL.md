---
name: apply
description: Bring the current repo into line with the house conventions standard — the single entry point. Assesses where the repo stands (not adopted / in sync / behind / drifted / ahead), then proposes and, on your consent, performs the right action — onboard a new or existing repo, upgrade to a newer version, reconcile drift in either direction, or just report standing. Read-only by default; never writes without surfacing the change and getting a yes. Use when starting work in a repo, after a session-start upgrade notice, to adopt the standard, or to upgrade/reconcile. The session-start hook detects and leaves an `.conventions/UPGRADE.md` marker; this skill is what acts on it.
---

# conventions

One skill: figure out where this repo stands relative to the house conventions standard, and
(with your okay) bring it in line. **Read-only by default** — the assessment and report never
write; every mutation is surfaced as a diff and gated on explicit consent. **No full-codebase
scan** — assessment reads two docs and compares a version/hash; it does not crawl the repo.

The canonical standard is bundled in this plugin:
- `${plugin}/CONVENTIONS.md` — the version-stamped source of truth (root of the plugin).
- `${plugin}/templates/` — project stubs and vendored config defaults.
- `${plugin}/CHANGELOG.md` — the per-version "why".

In a **consuming project**, the vendored copy lives at **`.conventions/CONVENTIONS.md`** (the
managed zone), not the project root. The project root holds the project's own soul (`ARCHITECTURE.md`).

## Step 1 — assess (always first, read-only, cheap)

1. Read **`ARCHITECTURE.md`** (if present) → then **`.conventions/CONVENTIONS.md`** (if present).
   Order matters: ARCHITECTURE's recorded divergences frame how the conventions are read, so a
   deliberate divergence is never mistaken for drift.
2. Classify the repo's **state** from the two docs + a version/hash compare against the bundled
   canonical (offline-tolerant — if a remote `conventions-source` can't be reached, note it and use
   the bundled copy):
   - **Not adopted** — no `.conventions/CONVENTIONS.md`. Distinguish *greenfield* (empty/new) from
     *brownfield* (existing repo with its own files).
   - **In sync** — version matches and content hash matches.
   - **Behind** — pinned `conventions-version` < canonical (upgrade available; an
     `.conventions/UPGRADE.md` marker may already flag it).
   - **Content-drifted** — same version, vendored content differs.
   - **Ahead / locally improved** — version higher, or local edits worth promoting upstream.

If invoked as **`--check`**, stop here: report the state and the standing, write nothing, propose
nothing. (For CI / scripting / a pure read-only look.)

## Step 2 — propose (still read-only) — branch on state

- **Not adopted → onboard.** Scaffold what's missing (never clobber existing files):
  - `.conventions/CONVENTIONS.md` — copy the bundled canonical **verbatim**; add the per-project pin
    to its frontmatter (`conventions-version` as-is, plus `conventions-source`). For
    `conventions-source`, **offer a choice, recommend the git repo**: (1) a git repo URL — canonical
    `https://github.com/vdhanaraj/conventions.git` or your own fork, public/private (`gh`/git
    credentials handle auth) *[recommended]*; (2) a local clone path for offline use.
  - From `templates/`: `ARCHITECTURE.md`, `README.md`, the thin root configs (`biome.json`,
    `tsconfig.json`, `lefthook.yml`) + the `.conventions/` base files (`biome.base.json`,
    `tsconfig.base.json`, `lefthook.base.yml`, `tailwind.base.css` for a UI surface) + the
    `.conventions/.gitignore` (ignores the transient `UPGRADE.md`). Skip configs the project won't
    use (absence = non-applicability).
  - **Agent instructions — reconcile, do not skip.** If `AGENTS.md` exists (brownfield), **merge in**
    the house pointers + the upgrade directive, preserving the project's content; if absent, scaffold
    it. Block to ensure is present:
    > Follow `.conventions/CONVENTIONS.md` for house style, `ARCHITECTURE.md` for what/why. **Once**, at
    > the start of the session, if `.conventions/UPGRADE.md` exists, read it and tell the user what
    > changed and offer to run `conventions:apply`. Do not raise it again unless the user asks.
  - `CLAUDE.md`: symlink to `AGENTS.md` if absent; if a real `CLAUDE.md` exists, surface it and
    reconcile (don't blind-symlink, don't clobber).
  - `_local/.gitignore` (`*` then `!.gitignore`); a root `.gitignore` if absent; `git init -b main`
    if no `.git`. Do not commit.
- **Behind → upgrade.** Show the `CHANGELOG` slice (entries newer than the pin — the "why"). Propose:
  pull canonical → `.conventions/CONVENTIONS.md`, bump the pin, and **delete `.conventions/UPGRADE.md`**.
  If the pinned version predates a **layout migration** (e.g. v2→v3 moved `CONVENTIONS.md` root →
  `.conventions/`), say so and recommend re-onboarding for now (full in-place relocation is not yet
  built).
- **Content-drifted → reconcile.** Surface the diff; for each hunk offer: **pull** canonical→project /
  **promote** project→canonical (apply to the standard, bump its `conventions-version`, add a CHANGELOG
  entry, open a PR against the conventions repo — your fork or upstream) / **note a divergence**.
- **Ahead → promote.** Same promote path.
- **In sync → brief.** Report standing; nothing to do.

## Step 3 — act (only on explicit consent)

Perform the chosen action. **Never silently overwrite** — always surface the diff first. Record any
deliberate divergence — **what varies and why** — in `ARCHITECTURE.md`'s *Divergences from CONVENTIONS*
section (never in CONVENTIONS.md); this includes overriding any vendored base. Rule by reason, not
decree: a divergence is legitimate, but its *why* goes in writing. After a completed upgrade, remove
`.conventions/UPGRADE.md`.

## Notes

- The **session-start hook** does the cheap deterministic detection and maintains
  `.conventions/UPGRADE.md`; this skill is the on-demand do-er the marker/`AGENTS.md` point at.
- `CONVENTIONS.md` is carried **whole and verbatim** in `.conventions/` — a project never stores a
  subset; applicability is contextual (decided by ARCHITECTURE/code), not a stored choice.
- The vendored config bases under `.conventions/` are tracked by this skill; the thin root configs are
  project-owned. `.conventions/UPGRADE.md` is gitignored and hook-managed.
