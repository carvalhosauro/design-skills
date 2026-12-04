#!/usr/bin/env bash
#
# package-skill.sh — zip one skill for upload to claude.ai (Customize → Skills).
#
# Usage: scripts/package-skill.sh <skill-dir> [out-dir]
#
# Writes <out-dir>/<name>.zip (default out-dir: dist/ at the repo root) with the skill
# folder as the zip root, leaving out tests/, UPSTREAM.md and dotfiles. Prints the zip
# path. The skill's frontmatter `name:` must exist and match its folder name.
set -euo pipefail

die() { echo "package-skill: $*" >&2; exit 1; }

[ $# -ge 1 ] && [ $# -le 2 ] || die "usage: package-skill.sh <skill-dir> [out-dir]"
[ -d "$1" ] || die "not a directory: $1"

skill_dir=$(cd "$1" && pwd)
dir_name=$(basename "$skill_dir")
[ -f "$skill_dir/SKILL.md" ] || die "SKILL.md not found in $skill_dir"

# name: from the frontmatter (the first --- block)
name=$(awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit}
            NR>1 && /^name:/ {sub(/^name:[ \t]*/, ""); gsub(/["\047]/, ""); print; exit}' \
       "$skill_dir/SKILL.md")
[ -n "$name" ] || die "no name: in the SKILL.md frontmatter of $skill_dir"
[ "$name" = "$dir_name" ] || die "name '$name' does not match folder '$dir_name'"

repo_root=$(cd "$(dirname "$0")/.." && pwd)
out_dir=${2:-$repo_root/dist}
mkdir -p "$out_dir"
out_dir=$(cd "$out_dir" && pwd)
zip_path=$out_dir/$name.zip

rm -f "$zip_path" # zip -r appends; start clean so deleted files don't linger
(cd "$(dirname "$skill_dir")" &&
  zip -rq "$zip_path" "$dir_name" -x "$dir_name/tests/*" "*/.*" "$dir_name/UPSTREAM.md")

echo "$zip_path"
