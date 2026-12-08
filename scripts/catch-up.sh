#!/usr/bin/env bash
# Reset work/ to the finished state of a session, so the next session starts clean.
#   scripts/catch-up.sh 03   -> work/ becomes checkpoints/session-03/
# Sessions 08-10 only change infra/, so they use checkpoint 07.
# The current work/ is saved to .backups/ first, nothing is lost.
set -euo pipefail

usage() { echo "Usage: scripts/catch-up.sh NN   (NN = session number 01 to 10)" >&2; exit 2; }

[[ $# -eq 1 ]] || usage
[[ "$1" =~ ^[0-9]{1,2}$ ]] || usage
session=$((10#$1))
if (( session < 1 || session > 10 )); then
  echo "There is no session $1. The course has sessions 01 to 10." >&2
  exit 2
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
checkpoint=$(( session > 7 ? 7 : session ))
source_dir="$root/checkpoints/session-$(printf '%02d' "$checkpoint")"
work="$root/work"

[[ -d "$source_dir" ]] || { echo "Checkpoint folder $source_dir is missing." >&2; exit 1; }

if [[ -d "$work" ]] && [[ -n "$(ls -A "$work" | grep -vx README.md || true)" ]]; then
  backup="$root/.backups/work-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$backup"
  cp -a "$work/." "$backup/"
  echo "Saved your previous work/ to ${backup#"$root"/}"
fi

mkdir -p "$work"
find "$work" -mindepth 1 -maxdepth 1 ! -name README.md -exec rm -rf {} +
cp -a "$source_dir/." "$work/"

if (( session != checkpoint )); then
  echo "Session $session only changes infra/, so work/ now holds checkpoint 07."
else
  echo "work/ now holds the finished state of session $(printf '%02d' "$session")."
fi
