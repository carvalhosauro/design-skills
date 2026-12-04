#!/usr/bin/env bash
# Structure, portability and privacy guards for every skill in skills/.
# Usage: tests/skills.test.sh [repo-root]   (default: this repo)
set -uo pipefail
cd "${1:-$(dirname "$0")/..}" || exit 1

fails=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL: $1"; fails=$((fails + 1)); }

# frontmatter <file> <key> → value of key in the first --- block
frontmatter() {
  awk -v k="$2" 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit}
                 NR>1 && index($0, k":")==1 {sub("^" k ":[ \t]*", ""); print; exit}' "$1"
}

shopt -s nullglob
skills=(skills/*/SKILL.md)
[ ${#skills[@]} -gt 0 ] || fail "no skills found under skills/"

for f in "${skills[@]}"; do
  dir=$(dirname "$f"); dname=$(basename "$dir")
  name=$(frontmatter "$f" name)
  desc=$(frontmatter "$f" description)

  [ "$name" = "$dname" ] && pass "$dname: name matches folder" || fail "$dname: name '$name' != folder"
  [[ "$name" =~ ^[a-z0-9-]{1,64}$ ]] && pass "$dname: name format" || fail "$dname: name format '$name'"
  if [[ "$desc" =~ ^[\>\|] ]]; then fail "$dname: description must be a single line (no YAML > or | block)"
  elif [ -n "$desc" ] && [ ${#desc} -le 1024 ]; then pass "$dname: description present, ${#desc} chars"
  else fail "$dname: description missing or ${#desc} > 1024 chars"; fi

  # every relative .md link in SKILL.md exists
  missing=""
  while IFS= read -r link; do
    [ -f "$dir/$link" ] || missing+=" $link"
  done < <(grep -oE '\]\([^)#:]+\.md\)' "$f" | sed -E 's/^\]\(//; s/\)$//' | sort -u)
  [ -z "$missing" ] && pass "$dname: links resolve" || fail "$dname: missing linked files:$missing"
done

# portability allow-list: .md anywhere; .html and images only under skills/*/components/;
# nothing else, and no executable bit
bad=$(find skills -type f 2>/dev/null | while IFS= read -r f; do
  if [ -x "$f" ]; then echo "$f"; continue; fi
  case "$f" in
    *.md) ;;
    skills/*/components/*.html|skills/*/components/*.png|skills/*/components/*.jpg| \
    skills/*/components/*.jpeg|skills/*/components/*.webp|skills/*/components/*.gif| \
    skills/*/components/*.svg) ;;
    *) echo "$f" ;;
  esac
done)
[ -z "$bad" ] && pass "skills are markdown only (+ html/images under components/)" \
  || fail "skills are markdown only (+ html/images under components/): $(echo $bad)"

# ui-taste: the self-check covers every state rule 16 requires
if [ -f skills/ui-taste/SKILL.md ]; then
  sc=$(sed -n '/^## Self-check/,$p' skills/ui-taste/SKILL.md)
  ok=1; for st in empty loading error finished; do grep -qi "$st" <<<"$sc" || ok=0; done
  [ $ok -eq 1 ] && pass "ui-taste: self-check covers empty/loading/error/finished" \
    || fail "ui-taste: self-check misses states from rule 16"
fi

# privacy: names in the untracked denylist never appear in tracked or new (unignored) files
if [ ! -f .privacy-denylist ]; then
  echo "WARN: no .privacy-denylist"; fail "privacy denylist missing (create it locally, never commit it)"
else
  grep -E -f .privacy-denylist /dev/null >/dev/null; rc=$?
  if [ $rc -gt 1 ]; then fail "privacy: .privacy-denylist has an invalid regex"
  else
    hits=$(git ls-files -z -co --exclude-standard | grep -zv '^\.privacy-denylist$' \
           | xargs -0 -r grep -liE -f .privacy-denylist --)
    [ -z "$hits" ] && pass "privacy: no denylisted names in tracked or new files" \
      || fail "privacy: denylisted names in: $hits"
  fi
fi

[ "$fails" -eq 0 ] || { echo "$fails check(s) failed"; exit 1; }
