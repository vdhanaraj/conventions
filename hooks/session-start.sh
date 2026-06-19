#!/bin/sh
# conventions — session-start hook (v3)
#
# Deterministic, dependency-free (POSIX sh). On repo open it compares the project's vendored copy
# (.conventions/CONVENTIONS.md) against the installed standard, prints a one-line status, and —
# crucially — MAINTAINS a durable marker, .conventions/UPGRADE.md:
#   - behind  -> writes UPGRADE.md (version delta + the CHANGELOG slice = the "why")
#   - in sync -> removes UPGRADE.md
# AGENTS.md tells the agent: if .conventions/UPGRADE.md exists, read it and offer conventions:apply.
# The marker (a file) is the reliable handoff, not passive stdout. Also detects content drift
# (same version, edited body).
#
# Offline: a local integer compare against the bundled standard. The hook writes ONLY inside
# .conventions/ (the tooling's owned zone) and degrades gracefully if it can't write.

set -u

conv_dir="./.conventions"
project_conv="$conv_dir/CONVENTIONS.md"
marker="$conv_dir/UPGRADE.md"
[ -f "$project_conv" ] || exit 0   # not a conventions project — stay silent

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
plugin_root=$(dirname "$script_dir")
canon_conv="$plugin_root/CONVENTIONS.md"
canon_changelog="$plugin_root/CHANGELOG.md"

read_version() { grep -m1 '^conventions-version:' "$1" 2>/dev/null | sed 's/[^0-9]//g'; }
body_hash() { awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {fm=0; next} !fm' "$1" 2>/dev/null | cksum; }
clear_marker() { [ -f "$marker" ] && rm -f "$marker" 2>/dev/null; return 0; }

local_ver=$(read_version "$project_conv")
canon_ver=$(read_version "$canon_conv")

if [ -z "$local_ver" ]; then
  echo "conventions: this repo's .conventions/CONVENTIONS.md has no version pin — run conventions:apply to set one."
  exit 0
fi
if [ -z "$canon_ver" ]; then
  echo "conventions: in this project at v$local_ver (installed standard not readable; skipped upstream check)."
  exit 0
fi

# --- same or ahead version: clear any stale marker ---
if [ "$canon_ver" -le "$local_ver" ]; then
  clear_marker
  if [ "$canon_ver" -eq "$local_ver" ] && [ "$(body_hash "$project_conv")" != "$(body_hash "$canon_conv")" ]; then
    echo "conventions: at v$local_ver but the vendored copy differs from the standard (content drift). Reconcile with conventions:apply (use 'conventions:apply --check' to inspect)."
    exit 0
  fi
  echo "conventions: in sync (v$local_ver)."
  exit 0
fi

# --- behind: maintain the marker (the durable handoff), print a lean status ---
# CHANGELOG slice = entries newer than the pin (everything above the pinned version's header).
changelog_slice=""
if [ -f "$canon_changelog" ]; then
  changelog_slice=$(awk -v pat="^## v${local_ver}([^0-9]|\$)" '$0 ~ pat {exit} {print}' "$canon_changelog")
fi

if [ -w "$conv_dir" ]; then
  {
    echo "# Conventions upgrade available: v$local_ver -> v$canon_ver"
    echo
    echo "Run \`conventions:apply\` to review and upgrade. What changed since v$local_ver:"
    echo
    if [ -n "$changelog_slice" ]; then printf '%s\n' "$changelog_slice"; else echo "(see the standard's CHANGELOG.md)"; fi
  } > "$marker" 2>/dev/null
fi

echo "conventions: v$local_ver -> v$canon_ver available — details in .conventions/UPGRADE.md; run conventions:apply to upgrade."
