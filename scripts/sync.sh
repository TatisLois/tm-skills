#!/usr/bin/env bash
# Pull upstream changes into skills whose metadata.source is a pinned GitHub tree URL.
# Three-way merges each file (base = pinned commit, theirs = upstream HEAD), so local
# edits in hybrid skills survive; overlapping edits get conflict markers.
# usage: scripts/sync.sh [--check] [skill-name...]
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/lib.sh

check=false
if [ "${1:-}" = --check ]; then check=true; shift; fi
[ $# -gt 0 ] || set -- $(ls skills)

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
stale=0

for name in "$@"; do
  dir="skills/$name"
  [ -f "$dir/SKILL.md" ] || continue
  [[ $(fm "$dir/SKILL.md" source) =~ $GITHUB_TREE ]] || continue
  repo=${BASH_REMATCH[1]} ref=${BASH_REMATCH[2]} path=${BASH_REMATCH[3]%/}
  clone="$tmp/${repo//\//_}"
  clone_once "$repo" "$clone"
  head=$(git -C "$clone" rev-parse HEAD)

  if git -C "$clone" diff --quiet "$ref" "$head" -- "$path"; then
    echo "$name: up to date"
    continue
  fi
  stale=1
  if $check; then
    echo "$name: stale, $(git -C "$clone" rev-list --count "$ref..$head" -- "$path") upstream commits"
    git -C "$clone" log --format='  %h %s' "$ref..$head" -- "$path"
    continue
  fi

  echo "$name: ${ref:0:7} -> ${head:0:7}"
  take_metadata "$dir/SKILL.md" "$tmp/keys"
  { git -C "$clone" ls-tree -r --name-only "$ref" -- "$path"
    git -C "$clone" ls-tree -r --name-only "$head" -- "$path"; } | sort -u |
  while read -r f; do
    rel=${f#"$path"/}
    mine="$dir/$rel"
    git -C "$clone" show "$ref:$f" > "$tmp/base" 2>/dev/null || : > "$tmp/base"
    if ! git -C "$clone" show "$head:$f" > "$tmp/theirs" 2>/dev/null; then
      if cmp -s "$mine" "$tmp/base"; then rm "$mine"; else echo "  $rel: deleted upstream, local copy kept"; fi
      continue
    fi
    mkdir -p "$(dirname "$mine")"
    [ -f "$mine" ] || : > "$mine"
    git merge-file -L local -L "upstream@${ref:0:7}" -L "upstream@${head:0:7}" \
      "$mine" "$tmp/base" "$tmp/theirs" || echo "  $rel: CONFLICT, resolve the markers"
  done
  perl -pi -e "s|/tree/$ref/|/tree/$head/|" "$tmp/keys"
  put_metadata "$dir/SKILL.md" "$tmp/keys"
done

if $check && [ $stale = 1 ]; then exit 1; fi
