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

# every entry directory is listed in INDEX.md
orphans=""
for d in "$LIB"/components/*/; do
  [ -d "$d" ] || continue
  n=$(basename "$d")
  grep -q "components/$n\b" "$LIB/INDEX.md" || orphans+=" $n"
done
[ -z "$orphans" ] && pass "every entry is indexed" || fail "entries missing from INDEX.md (orphans):$orphans"

shopt -s nullglob
for dir in "$LIB"/components/*/; do
  name=$(basename "$dir"); demo=$dir/demo.html; notes=$dir/NOTES.md
  for f in demo.html NOTES.md; do
    [ -f "$dir/$f" ] || fail "$name: $f missing"
  done
  [ -f "$demo" ] || continue

  order=""
  for m in CONSTANTS "PATTERN CORE" DEMO; do
    ln=$(grep -nF "// === $m ===" "$demo" | head -1 | cut -d: -f1)
    if [ -z "$ln" ]; then fail "$name: demo.html lacks marker '// === $m ==='"; else order+="$ln "; fi
  done
  set -- $order
  if [ $# -eq 3 ] && ! { [ "$1" -lt "$2" ] && [ "$2" -lt "$3" ]; }; then
    fail "$name: demo.html markers out of order (want CONSTANTS, PATTERN CORE, DEMO)"
  fi

  if grep -qE '(src|href)=["'\'']?(https?:)?//|url\(["'\'']?(https?:)?//|fetch\(|import\(|import .* from ["'\''](https?:)?//' "$demo"; then
    fail "$name: demo.html loads an external resource"
  else pass "$name: no external resources"; fi

  if [ -f "$notes" ]; then
    rows=$(sed -n '/^## Constants/,/^## /p' "$notes" | grep -E '^\| `[A-Z][A-Z0-9_]+`')
    if [ -z "$rows" ]; then fail "$name: NOTES.md has no documented constants (## Constants table)"; continue; fi
    lost=""; drift=""
    while IFS= read -r row; do
      c=$(echo "$row" | grep -oE '`[A-Z][A-Z0-9_]+`' | head -1 | tr -d '`')
      want=$(echo "$row" | cut -d'|' -f3 | grep -oE '[0-9]+(\.[0-9]+)?' | head -1)
      got=$(grep -oE "const $c = [0-9]+(\.[0-9]+)?" "$demo" | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$')
      if [ -z "$got" ]; then lost+=" $c"
      elif [ -n "$want" ] && [ "$want" != "$got" ]; then drift+=" $c($want≠$got)"; fi
    done <<< "$rows"
    [ -z "$lost" ] && [ -z "$drift" ] && pass "$name: documented constants match demo" \
      || fail "$name: constants not declared in demo:$lost; values differ:$drift"
  fi
done

# every entry says which existing libraries already do this (or "None known"), so agents
# reach for a library before porting the demo
nolib=""
for n in "$LIB"/components/*/NOTES.md; do
  [ -f "$n" ] || continue
  sec=$(sed -n '/^## Libraries/,/^## /p' "$n" | sed '1d;$d' | grep -E '^- |None known')
  [ -n "$sec" ] || nolib+=" $(basename "$(dirname "$n")")"
done
[ -z "$nolib" ] && pass "every entry lists libraries" || fail "NOTES.md without a ## Libraries section (list libs or say None known):$nolib"

# shared blocks: an entry may carry a copy of another entry's core (demos stay self-contained).
# Copies are fenced by the same marker lines as the source and must match it byte for byte.
src="$LIB/components/toast-stack/demo.html"
if [ -f "$src" ]; then
  block() { sed -n "\#$2#,\#$3#p" "$1"; }
  for d in "$LIB"/components/*/demo.html; do
    [ "$d" = "$src" ] && continue
    grep -q -- '--- toaster' "$d" || continue
    n=$(basename "$(dirname "$d")")
    if [ "$(block "$d" '/\* --- toaster styles' 'end toaster styles')" = "$(block "$src" '/\* --- toaster styles' 'end toaster styles')" ] \
       && [ "$(block "$d" '// --- toaster' '// --- end toaster')" = "$(block "$src" '// --- toaster' '// --- end toaster')" ] \
       && [ -n "$(block "$d" '// --- toaster' '// --- end toaster')" ]; then
      pass "$n: toaster copy matches toast-stack"
    else fail "$n: toaster copy differs from toast-stack (re-copy both marked blocks)"; fi
  done
fi

[ "$fails" -eq 0 ] || { echo "$fails check(s) failed"; exit 1; }
