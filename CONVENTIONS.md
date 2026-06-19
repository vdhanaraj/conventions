---
conventions-version: 3
---

# Conventions

> **Conventions** — project-agnostic house style (version in this file's frontmatter). These are
> *independent, individually-liftable* conventions: adopt some, all, or none. Nothing here is specific to
> any one project. Project-specific choices, the domain model, and any deliberate *divergences from these
> conventions* live in that project's `ARCHITECTURE.md`. This is a **paved road, not a wall** —
> *rule by reason, not decree:* follow a convention because its reasoning holds, and where a project leaves
> the road, the skills record **what varies and why** in `ARCHITECTURE.md`.
>
> This file is meant to be **invariant across projects** and managed from a single canonical source: each
> project carries a verbatim copy pinned to a version, and a drifted copy is **reconciled, not silently
> overwritten** — surface the diff and resolve it in either direction (a project can also teach the
> standard back).

---

## Repository layout — language-first roots

Top-level directories are **language roots**; services live inside them, named by **role**, not by
technology or deployment target (`app`/`api`, never `web`/`server`). A repo has exactly one `api`. The
language root is always present even for a single language, so adding a second later is cheap and nothing
cross-contaminates (each root keeps its own native tooling; CI runs per-root).

```
<repo>/
  _local/          # gitignored workspace (see §_local)
  <lang>/          # a language root (e.g. ts/) — a workspace if it has >1 package
    app/           #   user-facing surface       (@<repo>/app)
    api/           #   backend service           (@<repo>/api)
    core/          #   shared contract           (@<repo>/core)
```

**Backends are polyglot; the surface is one paved road.** The language-root structure exists so backend
capability is never capped by language — add a `py/` root beside `ts/` when a capability calls for it. The
user-facing surface is the deliberate counterpoint: **one well-paved stack (TS/React)**, so a shared design
system — components, tokens, and "symbols" from the UI/UX team — drops into the same structure in every
project. A project may still leave the road; it records what varies and why in `ARCHITECTURE.md`.

## The contract layer

**`core` is the contract within a language root; OpenAPI is the contract across language roots.** In a
single-language repo, `core` is shared directly by `app` and `api`: request/response shapes and domain
types live there and are imported by both sides, so there is no hand-mirrored client. Whether `core` is
types-only or also carries its validation schemas is a project choice (stated in `ARCHITECTURE.md`). If a
second language root is added, OpenAPI becomes the cross-root contract at that boundary.

## Multi-implementation & wiring

When a capability has more than one implementation, each hides behind a **stable interface selected at a
single wiring point** via configuration — never chosen ad-hoc elsewhere. External drivers and SDKs live
only in the implementation layer (e.g. `api/src/<capability>/`), never imported by request routers or
domain logic. Adding an implementation means adding a module and a case at the wiring point; nothing else
changes.

## Dependency rules

```
app   ← imports the contract from core; talks to api over HTTP/SSE only
api   ← imports the contract from core; uses implementation layers for all external systems
core  ← the contract; depends on nothing (or only its validation library)
```

Nothing outside the implementation layers imports an external driver/SDK directly. The user-facing
surface never imports backend code and never holds secrets.

## Routing & deep-linkability

Every navigable view has its **own URL**. The URL is the source of truth for *where you are* — which
page, which entity, which tab/filter — so every view is **bookmarkable, shareable, and refresh-safe** by
default. If a state is worth returning to, it lives in the URL; ephemeral state (hover, unsent form text)
does not.

- The user-facing surface is a **client-side-routed SPA** (`react-router` in the TS `app`). A *router*
  maps URL ↔ view and rewrites the URL on navigation — that, not a server framework, is what delivers
  deep links.
- **Path-based URLs** (`/projects/42/settings`) are the default, with the static server serving the app on any
  path (SPA fallback). Hash routing (`#/…`) is an acceptable fallback only where the server can't be
  configured.
- **No app-server framework (e.g. Next.js) for the surface.** It pulls server rendering, a Node runtime,
  and backend concerns into `app`, breaking the rule that `app` is a static surface that talks to `api`
  over HTTP/SSE only and holds no secrets. Backend logic lives in `api`.

## Visual appearance

The house look is **dark-first, dense, and colorful** — a systems/console aesthetic for operators and
agents, not a marketing surface — built as a uniform set of slots so design assets (components, tokens,
"symbols") drop in cleanly. It is the **paved default**: apply it without re-litigating or pestering the
user. Deviate only with reason, recorded as a divergence in `ARCHITECTURE.md`.

- **Mode and theme are independent axes.** *Mode* is dark or light — **dark is the default**, light a
  deliberate toggle. *Theme* is a color family. Never conflate them; applying either is a runtime
  CSS-variable swap, no component changes.
- **Themes are multi-hue**, never grayscale-plus-one-accent — each carries an accent, a secondary, and
  entity/chart colors. Palettes are sourced from **tweakcn** and vendored as token sets in the **shadcn
  token vocabulary** (`--background`/`--primary`/`--destructive`/`--chart-*`/`--sidebar-*`, exactly what
  tweakcn emits) so a new theme drops in natively. theme.ts swaps them at runtime; mode is the `.dark`
  class.
- **Components: shadcn/ui, copy-in and owned.** The surface builds on shadcn/ui components vendored *into*
  the repo (not a runtime dependency), themed by the tweakcn token sets above — shadcn's CSS-variable
  theming *is* `theme.ts`, so the look is unchanged. Tailwind + Radix are the accepted UI substrate: the
  one place a vetted dependency earns its keep (agent fluency + built-in accessibility). New work uses
  shadcn; a bespoke component is a noted exception, not the default.
- **The shell is fixed:** left sidebar navigation; the **user/account + settings menu sits bottom-left**;
  primary content fills the right.
- **Type is mono-forward** — the default is the **system mono stack** (`ui-monospace`, Menlo, …):
  zero-dependency and offline. A branded face (JetBrains Mono / Geist Mono, OFL) is an **optional**
  vendored upgrade, not required.
- **Developer- and agent-facing surfaces present operations identically.** When we expose a control plane
  (an API, an MCP/tool catalog — any operation surface devs or agents touch), each operation is surfaced
  the same way: grouped by class (read/write), one card per op showing its **name, a classification badge,
  a parameter table (name / type / required), a one-line description, and a "try it" affordance**, beside
  a fixed **connection panel** (endpoint, transport/protocol, auth, count registered, connect-a-client).
  The *same operation looks the same* whichever protocol frames it — only the labels change. *(How the
  catalog is produced is architecture; this is only how it's surfaced.)*
- **Reach for the house screen archetypes** rather than inventing: the data-table list, the detail editor,
  the settings/appearance page, and the control-plane catalog above.
- **Licensing:** theme token *values* are free; vendored third-party UI keeps its MIT/ISC notice; **if**
  you bundle the optional branded font, ship its OFL text.

## Settings & secrets

Runtime settings are handled with two non-negotiables, independent of domain:

- **Test before save, when appropriate.** A setting that points at something verifiable — a connection, a
  credential, an endpoint — offers a **test action** that validates it *before* it is persisted, so a
  broken configuration is never silently saved.
- **Secrets are never echoed back.** A secret is **write-only over the API**: it can be set, but reads
  return it masked or omitted — the value goes in and never comes back out. The user-facing surface never
  receives secret material (it holds none anyway — see §Dependency rules). A **negative test** proves the
  secret is not returned (see §Testing).

## Testing

Tests live next to the code they exercise, classified by **what they touch**, run with the root's native
runner:

- **Pure logic / services** → unit tests, dependencies mocked, no external infrastructure.
- **Infrastructure-touching** → integration tests against ephemeral, real infrastructure, with external
  services (LLMs, third-party APIs) mocked at their wiring seam so the suite is deterministic and offline.
- The `*.integration.*` suffix marks an integration test inside an otherwise-unit module.
- **Security- or correctness-critical paths** get explicit **negative** tests — malformed, expired,
  replayed, wrong-input cases must be proven to be rejected.

## Tooling & quality gates

- **Lint + format: Biome**, one config per language root. Formatting is **not a review topic** — the
  formatter decides, mechanically.
- **Git hooks: Lefthook** at the repo root, installed by a `prepare` script so hooks wire up on install.
  - **pre-commit** (staged files): Biome (autofix + re-stage) → typecheck.
  - **pre-push**: the affected unit suites.
- **Fail closed, fail fast.** A hook failure blocks the commit/push; `--no-verify` only in a genuine
  emergency, and say so. Hooks are a cheap *local* gate, not a substitute for CI.
- **CI runs the same checks** per root — the full suite, of which the pre-commit hook is the cheap subset.
- **Shared config ships as vendored base files**, not packages. `.conventions/` is the managed zone — it
  holds the vendored `CONVENTIONS.md`, the house config defaults (`biome.base.json`, `tsconfig.base.json`,
  `lefthook.base.yml`, `tailwind.base.css` for the UI token scale), and the hook-maintained `UPGRADE.md`
  marker (gitignored). Each root config **`extends`**/imports its local base by relative path and carries
  only this project's overrides. Copied in like everything else — a project can override, and records why
  in `ARCHITECTURE.md`. No config dependency, no network.
- **JSON config carries no comments.** Never add `"//"` keys — strict parsers and tools like Biome reject
  unknown keys (and it fails the scaffold's own gate). Rationale lives in prose, or a real comment only
  where the format is JSONC and the parser allows it.

## Supply chain

Dependencies are a **supply-chain liability first**, a convenience second. Add them deliberately: prefer a
few well-known, actively-maintained packages over many incidental ones, and prefer **single static
binaries** (Biome, Lefthook) over tooling that drags in a large transitive tree. Lockfiles are committed
and are the source of truth for what actually runs. A new runtime dependency must earn its place — a little
first-party code, or vendoring a small audited snippet, beats taking on an unvetted graph. When in doubt,
the answer is **no** until the need is real.

**Never hand-roll standard infrastructure** when a vetted library exists for it — web frameworks / HTTP
servers, protocol implementations (MCP), auth, crypto, parsers, serialization. Reinventing these is the
*opposite* of supply-chain safety: unvetted, subtle, first-party code replacing a widely-audited
dependency. The minimize-dependencies posture above is about the **incidental long tail** and deep
transitive trees — and the single-binary preference is about *dev tooling* — never the load-bearing
runtime core. **Do** use the official SDK/framework; **decline** the incidental utility you could write in
ten lines. The concrete defaults are the §House stack.

## House stack

The paved road for dependencies — the libraries to reach for by default, so an agent isn't choosing or
hand-rolling from scratch each time. A different choice is fine: record what varies and why in
`ARCHITECTURE.md`. TS roots today; Python equivalents land with the hybrid work.

- **Runtime & workspace** — pnpm (workspaces), Node LTS, Vite (app build + dev server).
- **Contract & validation** — Zod: the `core` contract, and the operation registry the control-plane
  catalog is generated from.
- **Surface (`app`)** — React, react-router, @tanstack/react-query (server state); shadcn/ui + Radix +
  Tailwind v4 + tweakcn (themes) + lucide-react (icons); native `fetch`.
- **Backend (`api`)** — Hono (web framework), @modelcontextprotocol/sdk (MCP — never hand-roll the
  protocol), jose (JWT/JWKS verification).
- **Data — by phase** (mirrors §Deployment): prototype → SQLite via better-sqlite3 (zero-infra;
  `node:sqlite` only for throwaway work — it is experimental); durable → Postgres via `pg`. Both through
  Drizzle (typed schema → migrations, per §Migrations).
- **Control plane (GraphQL)** — GraphQL Yoga (server), Pothos (code-first schema, generated from the Zod
  registry), graphql-request + react-query + gql.tada (client).
- **Testing & tooling** — Vitest; Biome and Lefthook (per §Tooling).

## Migrations

Migrations are **forward-only**: no rollbacks; to undo, write a new migration. This keeps the audit trail
intact. The schema's source of truth and the migration runner are a **project choice** stated in
`ARCHITECTURE.md` (hand-written SQL bundle, or generated from a typed schema). Either way, applied
migrations are recorded and an existing database can be **baselined** without re-running, so adopting the
runner never destroys data.

## Deployment

Deployment is **Docker-based** and configuration is **environment-driven** (no hardcoded values; state in
mounted volumes survives restarts). The specific topology — a single multi-stage image, or compose plus
dev servers — is a **project choice** stated in `ARCHITECTURE.md`, and may differ by phase.

## Ports

A project claims a **contiguous block of 10 ports**, all **environment-variable driven** (no hardcoded
ports). Within the block, the **last digit signals role**:

- `0` — primary user entrypoint (public)
- `1`–`4` — services with a public port
- `5`–`9` — backend/infra (LAN/VPC only)

The project's **specific block** is recorded in its `README.md` (project identity), not here. Block
allocation is human-managed: pick a free block by looking at what is already running.

## `_local`

`_local/` is a **gitignored workspace** for transient, personal artifacts — plans, proposals, scratch. It
stays present in the repo via a **self-ignoring** `.gitignore`:

```
# _local/.gitignore
*
!.gitignore
```

That ignores everything inside `_local/` except the `.gitignore` itself, which keeps the otherwise-empty
folder in a fresh clone. **Anything an agent needs to build the project must not live only here** — the
committed truth is `ARCHITECTURE.md` + this file. A proposal in `_local/` is private kickoff scratch;
decisions worth keeping migrate into `ARCHITECTURE.md`.

## Agent instructions

The agent-instructions file is **`AGENTS.md`** — the vendor-neutral standard, so any agent tool can read
it. `CLAUDE.md` is a **symlink to `AGENTS.md`** for native Claude Code pickup. Keep it a **thin pointer**:
follow `.conventions/CONVENTIONS.md` for *how we structure*, and `ARCHITECTURE.md` for *what this system
is and why*.

**Where the vendored standard lives.** A consuming project carries its copy of this file at
**`.conventions/CONVENTIONS.md`** — the managed zone (alongside the `*.base.*` configs and the
hook-maintained `.conventions/UPGRADE.md` marker), *not* the project root. The root holds the project's
own soul (`ARCHITECTURE.md`). (This standard's own home repo keeps `CONVENTIONS.md` at root — there it
*is* the soul; a consuming project vendors it as a managed dependency.)

## Extension mechanism

Extension is via **forks and pull requests**, not a plugin registry. Interfaces are designed with clean
seams as if a plugin API will exist, but no dynamic loader is built until there is real demand.
