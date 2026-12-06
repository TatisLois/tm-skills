#!/usr/bin/env bash
# Copy a skill from GitHub into skills/, pinned to the commit it was copied from.
# usage: scripts/add.sh <https://github.com/owner/repo/tree/branch/path/to/skill> [name]
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/lib.sh

[[ ${1:-} =~ $GITHUB_TREE ]] || { echo "usage: $0 <github tree url> [name]" >&2; exit 1; }
repo=${BASH_REMATCH[1]} branch=${BASH_REMATCH[2]} path=${BASH_REMATCH[3]%/}
name=${2:-$(basename "$path")}
dest="skills/$name"
[ ! -e "$dest" ] || { echo "$dest already exists" >&2; exit 1; }

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
clone_once "$repo" "$tmp/repo"
sha=$(git -C "$tmp/repo" rev-parse --verify --quiet "origin/$branch^{commit}" || git -C "$tmp/repo" rev-parse --verify "$branch^{commit}")

git -C "$tmp/repo" archive "$sha" "$path" | tar -x -C "$tmp"
mv "$tmp/$path" "$dest"

printf '  %s\n' "origin: external" "author: \"@${repo%%/*}\"" \
  "source: https://github.com/$repo/tree/$sha/$path" "domains: " "tags: " |
  grep -vxFf <(grep -E "$OUR_KEYS" "$dest/SKILL.md" | sed 's/: .*/: /') > "$tmp/keys" || true
put_metadata "$dest/SKILL.md" "$tmp/keys"

echo "Added $dest @ ${sha:0:7}. Fill in domains/tags, then run scripts/index.sh."
