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

# ref-library structure guard
RL=$ROOT/tests/ref-library.test.sh
reflib() { # reflib <dir>: valid ref-library fixture with one entry
  local c=$1/skills/ref-library/components/demo-entry
  mkdir -p "$c"
  printf '| Name | Aliases | What it is | Entry |\n|---|---|---|---|\n| demo | d | x | `components/demo-entry` |\n' > "$1/skills/ref-library/INDEX.md"
  printf '<script>\n// === CONSTANTS ===\nconst FOO_MS = 1;\n// === PATTERN CORE ===\n// === DEMO ===\n</script>\n' > "$c/demo.html"
  printf '## Libraries\n\n- somelib\n\n## Constants\n\n| Constant | Value |\n|---|---|\n| `FOO_MS` | 1 |\n' > "$c/NOTES.md"
}
expect_rl() { # expect_rl <name> <dir> <0|1> [substring]
  local out rc; out=$(bash "$RL" "$2" 2>&1); rc=$?
  if { [ "$3" = 0 ] && [ $rc -eq 0 ]; } || { [ "$3" = 1 ] && [ $rc -ne 0 ] && [[ "$out" == *"${4:-}"* ]]; }
  then pass "$1"; else fail "$1" "rc=$rc out=$(echo "$out" | grep FAIL | head -2)"; fi
}

reflib "$TMP/rl-ok";     expect_rl valid_ref_library_passes "$TMP/rl-ok" 0
reflib "$TMP/rl-idx";    sed -i 's/demo-entry`/missing-entry`/' "$TMP/rl-idx/skills/ref-library/INDEX.md"
expect_rl index_path_missing_fails "$TMP/rl-idx" 1 "missing-entry"
reflib "$TMP/rl-mark";   sed -i '/PATTERN CORE/d' "$TMP/rl-mark/skills/ref-library/components/demo-entry/demo.html"
expect_rl demo_missing_marker_fails "$TMP/rl-mark" 1 "PATTERN CORE"
reflib "$TMP/rl-ext";    echo '<script src="https://cdn.example/x.js"></script>' >> "$TMP/rl-ext/skills/ref-library/components/demo-entry/demo.html"
expect_rl demo_external_resource_fails "$TMP/rl-ext" 1 "external"
reflib "$TMP/rl-const";  printf '| `BAR_MS` | 2 |\n' >> "$TMP/rl-const/skills/ref-library/components/demo-entry/NOTES.md"
expect_rl constant_not_in_demo_fails "$TMP/rl-const" 1 "BAR_MS"
reflib "$TMP/rl-files";  rm "$TMP/rl-files/skills/ref-library/components/demo-entry/NOTES.md"
expect_rl entry_missing_notes_fails "$TMP/rl-files" 1 "NOTES.md"

D=skills/ref-library/components/demo-entry
reflib "$TMP/rl-val";    sed -i 's/| `FOO_MS` | 1 |/| `FOO_MS` | 2 |/' "$TMP/rl-val/$D/NOTES.md"
expect_rl constant_value_drift_fails "$TMP/rl-val" 1 "FOO_MS"
reflib "$TMP/rl-nocon";  printf '## What\n\nx\n' > "$TMP/rl-nocon/$D/NOTES.md"
expect_rl notes_without_constants_fails "$TMP/rl-nocon" 1 "no documented constants"
reflib "$TMP/rl-order";  printf '<script>\n// === PATTERN CORE ===\n// === CONSTANTS ===\nconst FOO_MS = 1;\n// === DEMO ===\n</script>\n' > "$TMP/rl-order/$D/demo.html"
expect_rl markers_out_of_order_fails "$TMP/rl-order" 1 "order"
reflib "$TMP/rl-orph";   cp -r "$TMP/rl-orph/$D" "$TMP/rl-orph/skills/ref-library/components/stray-entry"
expect_rl orphan_entry_fails "$TMP/rl-orph" 1 "stray-entry"
reflib "$TMP/rl-proto";  echo '<img src="//cdn.example/x.png">' >> "$TMP/rl-proto/$D/demo.html"
expect_rl protocol_relative_url_fails "$TMP/rl-proto" 1 "external"
reflib "$TMP/rl-imp";    echo "import x from 'https://esm.example/x';" >> "$TMP/rl-imp/$D/demo.html"
expect_rl static_import_url_fails "$TMP/rl-imp" 1 "external"

toastfix() { # toastfix <dir>: fixture with a toast-stack source and a demo-entry carrying its toaster copy
  reflib "$1"; local L=$1/skills/ref-library
  mkdir -p "$L/components/toast-stack"; cp "$1/$D/NOTES.md" "$L/components/toast-stack/"
  printf '| t | t | x | `components/toast-stack` |\n' >> "$L/INDEX.md"
  local blk='/* --- toaster styles --- */\n.t{}\n/* --- end toaster styles --- */\n<script>\n// === CONSTANTS ===\nconst FOO_MS = 1;\n// === PATTERN CORE ===\n// --- toaster ---\nfunction t(){}\n// --- end toaster ---\n// === DEMO ===\n</script>\n'
  printf "$blk" > "$L/components/toast-stack/demo.html"; printf "$blk" > "$1/$D/demo.html"
}
toastfix "$TMP/rl-copy";  expect_rl toaster_copy_in_sync_passes "$TMP/rl-copy" 0
toastfix "$TMP/rl-drift"; sed -i 's/function t(){}/function t(){ return 1; }/' "$TMP/rl-drift/$D/demo.html"
expect_rl toaster_copy_drift_fails "$TMP/rl-drift" 1 "toaster copy differs"

reflib "$TMP/rl-nolib";  sed -i '/## Libraries/,/^$/d; /^- somelib$/d' "$TMP/rl-nolib/$D/NOTES.md"
expect_rl notes_without_libraries_fails "$TMP/rl-nolib" 1 "Libraries"
reflib "$TMP/rl-none";   sed -i 's/^- somelib$/None known./' "$TMP/rl-none/$D/NOTES.md"
expect_rl libraries_none_known_passes "$TMP/rl-none" 0

# allow-list edge cases
fixture "$TMP/nested";    mkdir -p "$TMP/nested/skills/demo/references/components"
echo '<p>x</p>' > "$TMP/nested/skills/demo/references/components/x.html"
expect nested_components_html_fails "$TMP/nested" 1 "markdown"
fixture "$TMP/symlink";   ln -s references/a.md "$TMP/symlink/skills/demo/link.md"
expect symlink_in_skills_fails "$TMP/symlink" 1 "markdown"

[ "$fails" -eq 0 ] || { echo "$fails test(s) failed"; exit 1; }
