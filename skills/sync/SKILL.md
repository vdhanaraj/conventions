---
name: sync
description: Reconcile an EXISTING repo against the house conventions standard and pull upstream upgrades. Compares the project's vendored artifacts (CONVENTIONS.md + .conventions/*.base.*) against the version-stamped canonical, surfaces diffs, and resolves them in either direction — never silently overwrites. Use to check/upgrade a project's conventions, after a "newer version available" notice, or when conventions drift. For a brand-new repo use bootstrap instead.
---

# sync

Keep an existing project's conventions current with the standard, in **either direction**,
never silently. The canonical standard is bundled in this skill folder as `./CONVENTIONS.md`
(a symlink to the repo-root source of truth), and the project's pin tells you where its own
upstream lives.

## Step 0 — version check (always first)

1. Read the project's `CONVENTIONS.md` frontmatter: `conventions-version` (its version) and
   `conventions-source` (its upstream).
2. Resolve the canonical:
   - Default/personal: the bundled `./CONVENTIONS.md` (the installed standard) — offline, fast.
   - If `conventions-source` is a **remote** the user wants checked, `git fetch` it (or read the
     file at the latest tag). **Be offline-tolerant:** on any network/access failure, note it and
     fall back to the bundled copy. Never hard-fail.
3. Compare the integer `conventions-version` of project vs. canonical:
   - **Equal** → report `conventions in sync (vN)` and go to Step 2 (config drift can still exist).
   - **Canonical newer** → an upgrade is available. Show the `CHANGELOG.md` entries between the
     two versions, then continue.
   - **Project newer** → the project may be ahead of the standard (see "Promote", below).

## Step 1 — reconcile CONVENTIONS.md

`diff` the project's `CONVENTIONS.md` body against the canonical (ignore the project's pin
frontmatter — that's project-local).

- **Identical body** → in sync. Bump the project's `conventions-version` pin if it lagged.
- **They differ** → **surface the diff; never silently overwrite.** For each hunk, offer:
  - **Pull canonical → project** — the project is stale; update its copy and bump the pin.
  - **Promote project → canonical** — the project improved the standard; apply the change to the
    canonical `CONVENTIONS.md`, bump its `conventions-version`, add a `CHANGELOG.md` entry, and open a
    PR against the conventions repo (your fork, or upstream). The standard can learn from a project.
  - **Note as a deliberate divergence** — record **what varies and why** in the project's
    `ARCHITECTURE.md` (divergences live there, never in CONVENTIONS.md) and leave both copies as-is.
    Rule by reason, not decree: a divergence is legitimate, but it carries its *why* in writing.
- A difference already recorded as a divergence in `ARCHITECTURE.md` is **not drift** — don't
  re-flag it.

## Step 2 — reconcile the vendored configs

For each tracked base file the project has (`.conventions/biome.base.json`,
`tsconfig.base.json`, `lefthook.base.yml`), diff against the canonical `templates/.conventions/`
copy and resolve the same three ways (pull / promote / divergence). These are structured files —
prefer an exact diff.

- **Do not touch the project's root configs** (`biome.json`, `tsconfig.json`, `lefthook.yml`) —
  those are project-owned overrides that `extends` the base.
- **Additive upgrades are offered, not pushed:** if the canonical now ships a base file the
  project doesn't have (e.g. a newly added one), *mention* it and let the user adopt it if
  relevant — never push it onto a project that doesn't use that thing.

## Step 3 — report

State the resulting version, what was pulled/promoted/noted, and anything skipped (e.g. an
offline remote check that fell back to the bundled copy). Apply only what the user chose.

## Notes

- **No silent drift** is the whole point: surface, let the human resolve, allow changes to flow
  **both** directions.
- Conventions are **independent** — a project may not exercise some of them; that's contextual
  applicability, not a subset to track. Only deliberate *contradictions* are divergences.
