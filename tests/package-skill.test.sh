#!/usr/bin/env bash
# Tests scripts/package-skill.sh against throwaway fixture skills.
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PKG=$ROOT/scripts/package-skill.sh
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fails=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL: $1 — $2"; fails=$((fails + 1)); }

make_skill() { # make_skill <dir> <name-or-empty>
  mkdir -p "$1/references" "$1/tests"
  if [ -n "$2" ]; then
    printf -- '---\nname: %s\ndescription: demo\n---\nbody\n' "$2" > "$1/SKILL.md"
  else
    printf -- '---\ndescription: demo\n---\nbody\n' > "$1/SKILL.md"
  fi
  echo a > "$1/references/a.md"
  echo x > "$1/tests/x.sh"
  echo h > "$1/.hidden"
  echo u > "$1/UPSTREAM.md"
}

files_in() { unzip -Z1 "$1" | grep -v '/$' | LC_ALL=C sort | tr '\n' ' '; }

# packages_with_root_folder
make_skill "$TMP/s1/demo" demo
out=$(bash "$PKG" "$TMP/s1/demo" "$TMP/out1" 2>&1)
got=$(files_in "$TMP/out1/demo.zip" 2>/dev/null)
want="demo/SKILL.md demo/references/a.md "
if [ "$out" = "$TMP/out1/demo.zip" ] && [ "$got" = "$want" ]; then pass packages_with_root_folder
else fail packages_with_root_folder "stdout='$out' entries='$got'"; fi

# trailing_slash_and_other_cwd
got=$( (cd / && bash "$PKG" "$TMP/s1/demo/" "$TMP/out2" >/dev/null 2>&1) && files_in "$TMP/out2/demo.zip")
[ "$got" = "$want" ] && pass trailing_slash_and_other_cwd || fail trailing_slash_and_other_cwd "entries='$got'"

# relative_path
got=$( (cd "$TMP/s1" && bash "$PKG" demo out3 >/dev/null 2>&1) && files_in "$TMP/s1/out3/demo.zip")
[ "$got" = "$want" ] && pass relative_path || fail relative_path "entries='$got'"

# stale_file_removed_on_rerun
make_skill "$TMP/s2/demo" demo
bash "$PKG" "$TMP/s2/demo" "$TMP/out4" >/dev/null 2>&1
rm "$TMP/s2/demo/references/a.md"
bash "$PKG" "$TMP/s2/demo" "$TMP/out4" >/dev/null 2>&1
got=$(files_in "$TMP/out4/demo.zip")
[ "$got" = "demo/SKILL.md " ] && pass stale_file_removed_on_rerun || fail stale_file_removed_on_rerun "entries='$got'"

# expect_error <test-name> <dir> <stderr-substring>
expect_error() {
  local err rc
  err=$(bash "$PKG" "$2" "$TMP/outE" 2>&1 >/dev/null); rc=$?
  if [ "$rc" -ne 0 ] && [[ "$err" == *"$3"* ]]; then pass "$1"; else fail "$1" "rc=$rc stderr='$err'"; fi
}

mkdir -p "$TMP/s3/empty"
expect_error missing_skill_md "$TMP/s3/empty" "SKILL.md not found"

make_skill "$TMP/s4/demo" ""
expect_error missing_name "$TMP/s4/demo" "name"

make_skill "$TMP/s5/demo2" demo
expect_error name_mismatch "$TMP/s5/demo2" "does not match"

[ "$fails" -eq 0 ] || { echo "$fails test(s) failed"; exit 1; }
