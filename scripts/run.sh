#!/usr/bin/env bash
# Run a skill without installing it: send its instructions plus a request to an agent CLI.
# usage: scripts/run.sh <skill> [request...]
#   AGENT="codex exec" scripts/run.sh ...   use another agent (default: claude -p)
#   AGENT=cat scripts/run.sh ...            print the prompt instead of running it
set -euo pipefail
dir="$(cd "$(dirname "$0")/.." && pwd)/skills/${1:?usage: $0 <skill> [request...]}"
shift
[ -f "$dir/SKILL.md" ] || { echo "no skill at $dir" >&2; exit 1; }

{ echo "Follow these instructions. Files they mention are in $dir."
  echo
  awk '/^---$/ && n < 2 { n++; next } n >= 2' "$dir/SKILL.md"
  echo
  echo "Request: ${*:-Apply these instructions to the current directory.}"
} | ${AGENT:-claude -p}
