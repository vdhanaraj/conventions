# Changelog — house conventions

Versions track the `conventions-version` stamp in `CONVENTIONS.md`. The repo is tagged `vN`
to match. `conventions:apply` shows the entries between a project's pinned version and the
current one when offering an upgrade.

## v3

**First non-additive bump — a layout relocation.** Upgrading a v2 project means moving its vendored
`CONVENTIONS.md` from the repo root into `.conventions/`. In-place relocation in the skill isn't built
yet — re-onboard the project (or move the file by hand) to land on v3.

- **Layout: the managed zone.** In a consuming project the vendored `CONVENTIONS.md` now lives at
  **`.conventions/CONVENTIONS.md`** (beside the `*.base.*` configs and the hook's `UPGRADE.md` marker) —
  it's a managed dependency there, not the project's soul. The root keeps the project's own
  `ARCHITECTURE.md`. (This home repo keeps `CONVENTIONS.md` at root — there it *is* the soul.)
- **One skill replaces three.** `conventions:bootstrap`/`sync`/`orient` collapse into a single
  **`conventions:apply`** — assess → propose → act-on-consent (onboard / upgrade / reconcile / report).
  Read-only by default; `--check` forces pure read-only. Includes brownfield onboarding (reconcile an
  existing `AGENTS.md`/`CLAUDE.md`, never skip).
- **Upgrade-by-marker.** The session-start hook now **maintains `.conventions/UPGRADE.md`** (the version
  delta + the CHANGELOG "why"), writing it when behind and removing it when in sync. `AGENTS.md` reads
  the marker and offers `conventions:apply`. A durable file is the reliable handoff — the hook stops
  flooding the whole doc into context and stops relying on the model acting on passive stdout.

## v2

Additive + fixes — no existing rule changes, so projects on v1 upgrade cleanly.

- Adds **House stack** — the default library picks (the paved road for dependencies): pnpm + Vite, Zod,
  the shadcn/React surface stack, **Hono** + **@modelcontextprotocol/sdk** + **jose** on the api,
  **Drizzle** with a SQLite-(prototype) → Postgres-(durable) phase split, **GraphQL Yoga + Pothos**,
  Vitest. Reach for these by default; a different choice is a recorded divergence.
- **Supply chain** — adds the counterweight: **never hand-roll standard infrastructure** (web framework,
  MCP, auth, crypto, parsers). The minimize-dependencies posture targets the incidental long tail, not
  the load-bearing core; the single-binary preference is about dev tooling.
- **Tooling** — JSON config carries no comments (no `"//"` keys).
- **Visual** — the **system mono stack** is the default type (zero-dependency, offline); a branded face
  (JetBrains/Geist Mono, OFL) is optional. §Licensing OFL clause is now conditional on bundling it.
- **bootstrap** — `conventions-source` offers a choice recommending the canonical git repo (or your own
  fork / a local clone), instead of defaulting to the install path.
- **Fixes (day-one scaffold):** removed `"//"` comment keys that made `biome check` fail out of the box;
  made `tsconfig.base` resolution-neutral and moved module resolution to the root config (`Bundler` +
  `allowImportingTsExtensions` + `noEmit`), fixing the unstated companion every TS project had to add.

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
