# Changelog — house conventions

Versions track the `conventions-version` stamp in `CONVENTIONS.md`. The repo is tagged `vN`
to match. `conventions:sync` shows the entries between a project's pinned version and the
current one when offering an upgrade.

## v1 — initial

- First canonical cut of the house conventions: language-first roots, the `core` contract,
  single-wiring-point implementations, dependency rules, testing taxonomy, Biome + Lefthook
  gates, forward-only migrations, Docker/env-driven deploy, the 10-port block scheme, `_local`,
  `AGENTS.md`/`CLAUDE.md`, fork-and-PR extension.
- Ships vendored config defaults (`.conventions/biome.base.json`, `tsconfig.base.json`,
  `lefthook.base.yml`, `tailwind.base.css`) consumed via thin root configs that `extends`/import the
  local base.
- States the ethos: **paved road, not a wall — rule by reason, not decree.** Backends are polyglot;
  the surface is one paved TS/React road so design assets slot in uniformly. Skills record **what
  varies and why** in `ARCHITECTURE.md` whenever a project leaves the road.
- Adds **Supply chain** (supply-chain-first dependency posture; single binaries over dep trees).
- Adds **Routing & deep-linkability** (URL is the source of truth; client-routed SPA; no Next.js
  for the surface).
- Adds **Settings & secrets** (test-before-save when appropriate; secrets are write-only / never
  echoed back, proven by a negative test).
- Adds **Visual appearance** (dark-first, multi-hue tweakcn themes, **shadcn/ui copy-in components
  themed by the tweakcn tokens**, fixed left-sidebar shell with bottom-left user menu, mono-forward
  type, consistent control-plane presentation for dev/agent surfaces, house screen archetypes, UI
  licensing note).
