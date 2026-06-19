---
name: bootstrap
description: Stand up a NEW repo against the house conventions standard — scaffold the doc skeleton, a verbatim version-stamped CONVENTIONS.md, the project stubs, the vendored config defaults, _local, and the AGENTS.md/CLAUDE.md pointer. One-time. For an EXISTING repo (reconcile drift, pull upstream upgrades) use the sync skill instead. Never clobbers existing files.
---

# bootstrap

Stand up a **new** project from the house conventions standard. This is a one-time scaffold;
the ongoing relationship (reconcile drift, pull upgrades) belongs to the **sync** skill.

The canonical standard is **bundled in this skill folder**:

- `./CONVENTIONS.md` — the version-stamped source of truth (a symlink to the repo root copy).
- `./templates/` — the project stubs and vendored config defaults.

## Step 0 — confirm this is a CREATE

- **Target project** = the current working directory, unless the user names another path.
- Target has **no `CONVENTIONS.md`** → proceed with CREATE.
- Target **already has** one → stop and tell the user to use **sync** instead (that's the
  reconcile/upgrade path). Do not scaffold over an existing project.

## Step 1 — scaffold the skeleton

Write a file only if it does not already exist — **never clobber** the user's files.

1. Copy the bundled `./CONVENTIONS.md` **verbatim** to the project root, then add the
   **per-project pin** to its frontmatter (keep `conventions-version` as-is):
   ```yaml
   ---
   conventions-version: <N from the canonical>
   conventions-source: <where upstream lives>
   ---
   ```
   - For `conventions-source`, **offer a choice and recommend the git repo** (recommend, don't decree):
     1. a **git repo URL** — the canonical `https://github.com/vdhanaraj/conventions.git`, or your own
        fork of it, public or private (`gh`/git credentials handle auth). *Recommended; sync fetches
        upstream over git.*
     2. a **local clone path** — for offline use (sync resolves against it, no network)

     Write the chosen value into the pin; default the selection to the canonical git repo.
2. From `./templates/`, drop in the project stubs and configs. Replace `{{PROJECT}}` with the
   repo directory name; leave `{{PORT_BLOCK}}` and the `<!-- … -->` / `(to design)` placeholders.
   - Docs: `ARCHITECTURE.md`, `README.md`, `AGENTS.md`.
   - Configs: `biome.json`, `tsconfig.json`, `lefthook.yml` (thin, project-owned) and the
     `.conventions/` base files (`biome.base.json`, `tsconfig.base.json`, `lefthook.base.yml`,
     `tailwind.base.css` for a UI surface). The root configs `extends`/import the local base via a
     relative path — no packages, no network.
   - Skip any config the project won't use (e.g. no TypeScript → omit the tsconfig pair). Absence
     is how non-applicability is expressed; do not scaffold what the project doesn't need.
3. Create the symlink: `ln -s AGENTS.md CLAUDE.md`.
4. Create `_local/.gitignore` containing exactly two lines:
   ```
   *
   !.gitignore
   ```
5. Create a root `.gitignore` if absent: `node_modules/`, `dist/`, `build/`, `*.tsbuildinfo`,
   `.env`, `.env.*`, `!.env.example`, `.DS_Store`.
6. If there is no `.git`, run `git init -b main`. **Do not commit** — leave that to the user.

## Step 2 — report and hand off

Report what was created. Remind the user to:

- fill the **port block** in `README.md` and the leading **why / domain-model** and
  **(to design)** sections in `ARCHITECTURE.md`;
- record any deliberate **divergence** from the standard — **what varies and why** — in the
  *Divergences from CONVENTIONS* section of `ARCHITECTURE.md` (never in `CONVENTIONS.md`). The
  conventions are a paved road, not a wall: leaving the road is fine when reasoned, but the reason gets
  written down. This applies to overriding any vendored base (`biome`/`tsconfig`/`lefthook`/`tailwind`)
  too — note non-trivial overrides and why;
- run **sync** from now on to stay current — bootstrap's job is done.

## Notes

- `CONVENTIONS.md` is carried **whole and verbatim** — a project never stores a subset. Which
  conventions *apply* is contextual (decided by what ARCHITECTURE/code say), not a stored choice.
- The config defaults are **vendored files**, not dependencies. The base files under
  `.conventions/` are tracked by sync; the root configs are project-owned.
