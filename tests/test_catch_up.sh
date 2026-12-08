#!/usr/bin/env bash
# Tests scripts/catch-up.sh on a throwaway copy of the repository.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/scripts" "$tmp/work"
cp "$root/scripts/catch-up.sh" "$tmp/scripts/"
cp "$root/work/README.md" "$tmp/work/"
rsync -a --exclude node_modules --exclude dist --exclude .angular --exclude __pycache__ \
  "$root/checkpoints/" "$tmp/checkpoints/"

fail() { echo "FAIL: $*" >&2; exit 1; }
same() { diff -r --exclude=README.md "$tmp/work" "$tmp/checkpoints/$1" >/dev/null || fail "work/ differs from $1"; }

echo "draft" > "$tmp/work/my-notes.txt"
"$tmp/scripts/catch-up.sh" 03 >/dev/null
same session-03
[[ -f "$tmp/work/README.md" ]] || fail "work/README.md was removed"
ls "$tmp"/.backups/work-*/my-notes.txt >/dev/null 2>&1 || fail "previous work/ was not backed up"

out=$("$tmp/scripts/catch-up.sh" 09)
same session-07
[[ "$out" == *"checkpoint 07"* ]] || fail "09 did not say it uses checkpoint 07"

"$tmp/scripts/catch-up.sh" 1 >/dev/null
same session-01

set +e
err=$("$tmp/scripts/catch-up.sh" 11 2>&1); code=$?
set -e
[[ $code -ne 0 ]] || fail "11 did not fail"
[[ "$err" == *"There is no session 11"* ]] || fail "11 gave no clear message: $err"
same session-01   # work/ untouched by the failed call

echo "catch-up: all scenarios pass"
