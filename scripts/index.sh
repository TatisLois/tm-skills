#!/usr/bin/env bash
# Regenerate the README skills and prompts tables between index markers.
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/lib.sh

first_sentence() {
  printf '%s' "$1" | sed 's/\. .*/./'
}

build_index() {
  printf '| Skill | Description |\n| --- | --- |\n'
  for f in skills/*/SKILL.md; do
    [ -f "$f" ] || continue
    name=$(fm "$f" name)
    desc=$(first_sentence "$(fm "$f" description)")
    printf '| [`/tm:%s`](%s) | %s |\n' "$name" "$f" "$desc"
  done

  has_prompts=0
  for f in prompts/*.md; do
    [ -f "$f" ] || continue
    [ "$(basename "$f")" = "README.md" ] && continue
    has_prompts=1
    break
  done

  if [ "$has_prompts" -eq 1 ]; then
    printf '\n### Prompts\n\n| Prompt | Description |\n| --- | --- |\n'
    for f in prompts/*.md; do
      [ -f "$f" ] || continue
      [ "$(basename "$f")" = "README.md" ] && continue
      title=$(fm "$f" title)
      [ -n "$title" ] || title=$(basename "$f" .md)
      desc=$(first_sentence "$(fm "$f" description)")
      printf '| [%s](%s) | %s |\n' "$title" "$f" "$desc"
    done
  fi
}

index=$(build_index)

INDEX=$index awk '
  /<!-- index:start -->/ { print; print ""; print ENVIRON["INDEX"]; print ""; skip = 1; next }
  /<!-- index:end -->/ { skip = 0 }
  !skip' README.md > README.md.tmp && mv README.md.tmp README.md
