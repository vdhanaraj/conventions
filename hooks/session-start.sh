#!/bin/sh
# conventions — session-start hook
#
# Deterministic, dependency-free (POSIX sh). Runs when a repo is opened. Compares the project's
# vendored conventions against the installed standard's, and:
#   - always prints a one-line status,
#   - detects CONTENT DRIFT cheaply: at the same version, a content-hash mismatch of the vendored
#     CONVENTIONS.md (body only) means it was edited without a version bump,
#   - when the project is behind, injects ARCHITECTURE.md + CONVENTIONS.md so the session starts
#     grounded (the "adaptive" payload), and points at the sync skill.
# stdout is added to the agent's session context. Judgment-level drift (documented vs. undocumented
# divergence) is the orient skill's job; the hook only does the cheap deterministic checks.
#
# No network: the check is a local integer compare against the bundled standard, so it is fast
# and offline. Remote-source upgrades are the sync skill's job.

set -u

# --- locate the project (cwd) and the installed standard (this plugin) -------------------------
project_conv="./CONVENTIONS.md"
[ -f "$project_conv" ] || exit 0   # not a conventions project — stay silent

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
plugin_root=$(dirname "$script_dir")
canon_conv="$plugin_root/CONVENTIONS.md"

# --- read the integer version stamps ----------------------------------------------------------
read_version() {
  # first `conventions-version: N` line, digits only
  grep -m1 '^conventions-version:' "$1" 2>/dev/null | sed 's/[^0-9]//g'
}

body_hash() {
  # checksum of the doc BODY — strips the leading frontmatter block so the project's pin
  # (conventions-source etc.) doesn't count as a difference. cksum is POSIX, always present.
  awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {fm=0; next} !fm' "$1" 2>/dev/null | cksum
}

local_ver=$(read_version "$project_conv")
canon_ver=$(read_version "$canon_conv")

# project copy isn't stamped (or unreadable) — nudge gently, don't fail
if [ -z "$local_ver" ]; then
  echo "conventions: this repo's CONVENTIONS.md has no version pin — run conventions:sync to set one."
  exit 0
fi

# can't read the installed standard — report sync status only
if [ -z "$canon_ver" ]; then
  echo "conventions: in this project at v$local_ver (installed standard not readable; skipped upstream check)."
  exit 0
fi

# --- compare ----------------------------------------------------------------------------------
if [ "$canon_ver" -le "$local_ver" ]; then
  # same (or ahead) version — check for content drift: vendored copy edited without a version bump
  if [ "$canon_ver" -eq "$local_ver" ] && [ "$(body_hash "$project_conv")" != "$(body_hash "$canon_conv")" ]; then
    echo "conventions: at v$local_ver but the vendored CONVENTIONS.md differs from the standard (content drift). Reconcile with conventions:sync, or 'conventions:orient --deep' to see the diff."
    exit 0
  fi
  echo "conventions: in sync (v$local_ver)."
  exit 0
fi

# behind: adaptive payload
echo "conventions: v$local_ver -> v$canon_ver available. Review with conventions:orient, upgrade with conventions:sync."
echo

echo "----- ARCHITECTURE.md (this project) -----"
if [ -f "./ARCHITECTURE.md" ]; then cat "./ARCHITECTURE.md"; else echo "(none)"; fi
echo
echo "----- CONVENTIONS.md (this project, v$local_ver) -----"
cat "$project_conv"
