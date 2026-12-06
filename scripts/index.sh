#!/usr/bin/env bash
# Regenerate the README index, grouped by domain. An item appears under each of its domains.
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/lib.sh

rows() {
  for f in skills/*/SKILL.md prompts/*.md; do
    [ -f "$f" ] || continue
    case $f in skills/*) kind=skill; title=$(fm "$f" name) ;; *) kind=prompt; title=$(fm "$f" title) ;; esac
    domains=$(fm "$f" domains); [ -n "$domains" ] || domains=uncategorized
    echo "$domains" | tr ',' '\n' | while read -r d; do
      [ -n "$d" ] || continue
      printf '%s\t| [%s](%s) | %s | %s | %s | %s |\n' "$d" "$title" "$f" "$kind" \
        "$(fm "$f" origin)" "$(fm "$f" tags)" "$(fm "$f" description | sed 's/\. .*/./')"
    done
  done | sort
}

index=$(rows | awk -F'\t' '
  $1 != d { d = $1; printf "\n### %s\n\n| Name | Kind | Origin | Tags | Description |\n| --- | --- | --- | --- | --- |\n", d }
  { print $2 }')

INDEX=$index awk '
  /<!-- index:start -->/ { print; print ENVIRON["INDEX"]; print ""; skip = 1; next }
  /<!-- index:end -->/ { skip = 0 }
  !skip' README.md > README.md.tmp && mv README.md.tmp README.md
