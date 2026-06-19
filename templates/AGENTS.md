# Agent instructions

Vendor-neutral agent guide for **{{PROJECT}}**. (`CLAUDE.md` is a symlink to this file for native Claude
Code pickup.)

- **What this system is and why** — read [ARCHITECTURE.md](ARCHITECTURE.md). It is the durable source of
  truth; build from it.
- **How we structure things** — follow [.conventions/CONVENTIONS.md](.conventions/CONVENTIONS.md):
  language-first roots, the `core` contract, single-wiring-point implementations, forward-only migrations,
  Biome + Lefthook, fail-closed gates.
- **Transient plans/proposals** live in `_local/` (gitignored) and are *not* the source of truth. If a
  plan and `ARCHITECTURE.md` disagree, `ARCHITECTURE.md` wins or gets corrected — never silently.
- **Conventions upgrades:** **once, at the start of the session**, if
  [.conventions/UPGRADE.md](.conventions/UPGRADE.md) exists, read it and tell the user what changed and
  offer to run `conventions:apply`. **Do not raise it again unless the user asks.** Never apply an
  upgrade without consent.

Keep this file a thin pointer. Durable design belongs in `ARCHITECTURE.md`; house style in
`.conventions/CONVENTIONS.md`.
