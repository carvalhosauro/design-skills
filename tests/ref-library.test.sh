#!/usr/bin/env bash
# Structure guard for skills/ref-library: index paths, entry files, demo markers,
# no external resources, and every documented constant present in its demo.
# Usage: tests/ref-library.test.sh [repo-root]   (default: this repo)
set -uo pipefail
cd "${1:-$(dirname "$0")/..}" || exit 1

fails=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL: $1"; fails=$((fails + 1)); }

LIB=skills/ref-library
[ -d "$LIB" ] || { echo "ok   no $LIB (skipped)"; exit 0; }
[ -f "$LIB/INDEX.md" ] || { fail "$LIB/INDEX.md missing"; exit 1; }

# every components/... path named in INDEX.md exists
missing=""
for p in $(grep -oE 'components/[a-z0-9-]+' "$LIB/INDEX.md" | sort -u); do
  [ -d "$LIB/$p" ] || missing+=" $p"
done
[ -z "$missing" ] && pass "index paths exist" || fail "index paths missing:$missing"

shopt -s nullglob
for dir in "$LIB"/components/*/; do
  name=$(basename "$dir"); demo=$dir/demo.html; notes=$dir/NOTES.md
  for f in demo.html NOTES.md; do
    [ -f "$dir/$f" ] || fail "$name: $f missing"
  done
  [ -f "$demo" ] || continue

  for m in "=== CONSTANTS ===" "=== PATTERN CORE ===" "=== DEMO ==="; do
    grep -qF "$m" "$demo" || fail "$name: demo.html lacks marker '$m'"
  done

  if grep -qE 'src="https?:|href="https?:|url\(["'\'']?https?:|fetch\(|import\(' "$demo"; then
    fail "$name: demo.html loads an external resource"
  else pass "$name: no external resources"; fi

  if [ -f "$notes" ]; then
    lost=""
    for c in $(sed -n '/^## Constants/,/^## /p' "$notes" | grep -oE '^\| `[A-Z][A-Z0-9_]+`' | tr -d '|` '); do
      grep -qw "$c" "$demo" || lost+=" $c"
    done
    [ -z "$lost" ] && pass "$name: documented constants present in demo" \
      || fail "$name: constants documented but not in demo:$lost"
  fi
done

[ "$fails" -eq 0 ] || { echo "$fails check(s) failed"; exit 1; }
