#!/usr/bin/env bash
# Checks the plugin manifests, license and ignore rules.
set -uo pipefail
cd "$(dirname "$0")/.."

fails=0
check() { # check <label> <command...>
  local label=$1; shift
  if "$@" >/dev/null 2>&1; then echo "ok   $label"; else echo "FAIL: $label"; fails=$((fails + 1)); fi
}

M=.claude-plugin/marketplace.json
P=.claude-plugin/plugin.json

check "marketplace.json parses"        jq -e . "$M"
check "plugin.json parses"             jq -e . "$P"
check "marketplace name"               jq -e '.name == "carvalhosauro"' "$M"
check "marketplace plugin name"        jq -e '.plugins[0].name == "design-skills"' "$M"
check "marketplace plugin source"      jq -e '.plugins[0].source == "./"' "$M"
check "plugin name"                    jq -e '.name == "design-skills"' "$P"
check "plugin license"                 jq -e '.license == "MIT"' "$P"
check "LICENSE is MIT"                 grep -q "MIT License" LICENSE
check ".gitignore has dist/"           grep -qx "dist/" .gitignore
check ".gitignore has denylist"        grep -qx ".privacy-denylist" .gitignore

[ "$fails" -eq 0 ] || { echo "$fails check(s) failed"; exit 1; }
