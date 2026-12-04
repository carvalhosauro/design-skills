#!/usr/bin/env bash
# Red-path tests for tests/skills.test.sh: each fixture must make the guard fail.
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
GUARD=$ROOT/tests/skills.test.sh
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fails=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL: $1 — $2"; fails=$((fails + 1)); }

# fixture <dir>: a git repo with one valid skill and a valid denylist; guard passes on it
fixture() {
  mkdir -p "$1/skills/demo/references"
  git -C "$1" init -q
  printf -- '---\nname: demo\ndescription: demo skill\n---\nSee [a](references/a.md).\n' > "$1/skills/demo/SKILL.md"
  echo a > "$1/skills/demo/references/a.md"
  echo 'secretname' > "$1/.privacy-denylist"
  git -C "$1" add skills
}

expect() { # expect <name> <dir> <0|1> [stdout-substring]
  local out rc; out=$(bash "$GUARD" "$2" 2>&1); rc=$?
  if { [ "$3" = 0 ] && [ $rc -eq 0 ]; } || { [ "$3" = 1 ] && [ $rc -ne 0 ] && [[ "$out" == *"${4:-}"* ]]; }
  then pass "$1"; else fail "$1" "rc=$rc out=$(echo "$out" | grep FAIL | head -2)"; fi
}

fixture "$TMP/ok";        expect valid_fixture_passes "$TMP/ok" 0

fixture "$TMP/badre";     echo 'foo(' >> "$TMP/badre/.privacy-denylist"
expect invalid_denylist_regex_fails "$TMP/badre" 1 "invalid regex"

fixture "$TMP/untracked"; echo 'mentions SecretName here' > "$TMP/untracked/skills/demo/references/new.md"
expect untracked_file_with_name_fails "$TMP/untracked" 1 "privacy"

fixture "$TMP/folded"
printf -- '---\nname: demo\ndescription: >\n  folded text\n---\nSee [a](references/a.md).\n' > "$TMP/folded/skills/demo/SKILL.md"
expect folded_description_fails "$TMP/folded" 1 "single line"

fixture "$TMP/long"
printf -- '---\nname: demo\ndescription: %s\n---\nSee [a](references/a.md).\n' "$(printf 'x%.0s' {1..1025})" > "$TMP/long/skills/demo/SKILL.md"
expect long_description_fails "$TMP/long" 1 "1024"

# portability allow-list
fixture "$TMP/htmlout";   echo '<p>x</p>' > "$TMP/htmlout/skills/demo/x.html"; git -C "$TMP/htmlout" add skills
expect html_outside_components_fails "$TMP/htmlout" 1 "markdown"

fixture "$TMP/jsfile";    mkdir -p "$TMP/jsfile/skills/demo/components/a"; echo 'x' > "$TMP/jsfile/skills/demo/components/a/x.js"
expect js_file_fails "$TMP/jsfile" 1 "markdown"

fixture "$TMP/txtfile";   echo 'x' > "$TMP/txtfile/skills/demo/notes.txt"
expect unknown_extension_fails "$TMP/txtfile" 1 "markdown"

fixture "$TMP/htmlin";    mkdir -p "$TMP/htmlin/skills/demo/components/a"
echo '<p>x</p>' > "$TMP/htmlin/skills/demo/components/a/demo.html"; printf 'png' > "$TMP/htmlin/skills/demo/components/a/a.png"
expect html_in_components_passes "$TMP/htmlin" 0

[ "$fails" -eq 0 ] || { echo "$fails test(s) failed"; exit 1; }
