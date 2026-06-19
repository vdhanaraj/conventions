# Architecture

The durable truth of **{{PROJECT}}**: what it is, and why it is shaped this way. House style (layout,
ports, wiring, tooling) lives in [CONVENTIONS.md](.conventions/CONVENTIONS.md); this file is what is specific and
durable to *this* system. Transient plans/proposals live in `_local/` and are **not** the source of truth
— this file is. Sections marked *(to design)* describe intent, not settled detail.

---

## Why this exists

<!-- The telos. Why does this system exist, and what does it refuse to do? Lead with it; everything below
     serves it. Keep the why and the how inseparable where they genuinely are. -->

## The <domain> model — everything serves it

<!-- The leading domain concept (e.g. "claim model", "canon model", "trust model"). Define the core
     primitives and the load-bearing rules that protect them. This section leads because everything else
     serves it. -->

## System shape

Per [CONVENTIONS.md](.conventions/CONVENTIONS.md) (language-first roots):

- **`ts/app`** — <user-facing surface>
- **`ts/api`** — <backend / domain logic>
- **`ts/core`** — <the shared contract>
- **Storage** *(to design)* — <engine + why; sits behind the storage wiring point>
- **External providers** — <behind the wiring point, swappable>

## Divergences from CONVENTIONS

<!-- Anywhere this project deliberately departs from the house standard, and why. Divergences live HERE,
     never in CONVENTIONS.md. If there are none, say so. This is also where `conventions:apply` looks
     before flagging drift — a recorded divergence is not drift. -->

## Data model

<!-- (to design) -->
