#!/usr/bin/env bash
# Locate, browse, search, read, add, and remove markdown prompts from a configured directory.
#
# Resolution order:
#   1. $TM_PROMPTS_DIR
#   2. ~/.config/tm/prompts-source (single-line path; leading ~ expanded)
#   3. Sibling ../../prompts directory relative to this skill (following symlinks)
#
# Usage:
#   prompts.sh source
#   prompts.sh set-source [--create] <dir>
#   prompts.sh list [filter]
#   prompts.sh show <name>
#   prompts.sh raw <name>
#   prompts.sh add <slug> [options] [< prompt-body]
#   prompts.sh remove <slug>

set -euo pipefail

CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/tm/prompts-source"

resolve_realpath() {
  local target="$1"
  while [ -L "$target" ]; do
    local dir link
    dir="$(cd -P "$(dirname "$target")" && pwd)"
    link="$(readlink "$target")"
    case "$link" in
      /*) target="$link" ;;
      *) target="$dir/$link" ;;
    esac
  done
  if [ -d "$target" ]; then
    (cd -P "$target" && pwd)
  else
    printf '%s/%s\n' "$(cd -P "$(dirname "$target")" && pwd)" "$(basename "$target")"
  fi
}

expand_tilde() {
  case "$1" in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s/%s\n' "$HOME" "${1#~/}" ;;
    *) printf '%s\n' "$1" ;;
  esac
}

resolve_source() {
  local candidate="" via=""

  if [ -n "${TM_PROMPTS_DIR:-}" ]; then
    candidate="$(expand_tilde "$TM_PROMPTS_DIR")"
    via="env"
    if [ -d "$candidate" ]; then
      printf '%s\t%s\n' "$(resolve_realpath "$candidate")" "$via"
      return 0
    fi
    printf 'NO_SOURCE\tTM_PROMPTS_DIR points to missing directory: %s\n' "$candidate" >&2
    return 2
  fi

  if [ -f "$CONFIG_FILE" ]; then
    candidate="$(awk 'NF && $1 !~ /^#/ { sub(/^[ \t]+/, ""); sub(/[ \t]+$/, ""); print; exit }' "$CONFIG_FILE")"
    if [ -n "$candidate" ]; then
      candidate="$(expand_tilde "$candidate")"
      via="config"
      if [ -d "$candidate" ]; then
        printf '%s\t%s\n' "$(resolve_realpath "$candidate")" "$via"
        return 0
      fi
      printf 'NO_SOURCE\tConfigured source does not exist: %s (%s)\n' "$candidate" "$CONFIG_FILE" >&2
      return 2
    fi
  fi

  local script_real skill_dir sibling
  script_real="$(resolve_realpath "$0")"
  skill_dir="$(dirname "$(dirname "$script_real")")"
  sibling="$(dirname "$(dirname "$skill_dir")")/prompts"
  if [ -d "$sibling" ]; then
    printf '%s\t%s\n' "$(resolve_realpath "$sibling")" "bundled"
    return 0
  fi

  printf 'NO_SOURCE\tNo prompts folder configured. Set %s or TM_PROMPTS_DIR.\n' "$CONFIG_FILE" >&2
  return 2
}

require_writable_source() {
  local src_line src_dir
  src_line="$(resolve_source)"
  src_dir="${src_line%%	*}"
  case "$src_dir" in
    */.claude/plugins/cache/*|*/.cursor/plugins/cache/*)
      printf 'CACHE_SOURCE\tResolved prompts folder is a plugin cache (%s). Run set-source <writable-dir> first.\n' "$src_dir" >&2
      return 3
      ;;
  esac
  printf '%s\n' "$src_dir"
}

maybe_reindex() {
  local src_dir="$1"
  local parent index_script
  parent="$(dirname "$src_dir")"
  index_script="$parent/scripts/index.sh"
  if [ -x "$index_script" ] && [ -f "$parent/README.md" ]; then
    "$index_script" >/dev/null
  fi
}

yaml_scalar() {
  local val="$1"
  # Quote if empty or contains YAML-special characters or leading/trailing whitespace.
  case "$val" in
    ""|*"\""*|*":"*|*"#"*|*"["*|*"]"*|*"{"*|*"}"*|*"@"*|*"&"*|*"*"*|*"!"*|*"|"*|*">"*|*"'"*|*"%"*|*"\`"*|" "*|*" ")
      val="${val//\\/\\\\}"
      val="${val//\"/\\\"}"
      printf '"%s"' "$val"
      ;;
    *)
      printf '%s' "$val"
      ;;
  esac
}

fm_field() {
  awk -v k="$2" '
    NR == 1 && $0 != "---" { exit }
    /^---$/ { n++; next }
    n == 1 {
      line = $0
      sub(/^[ \t]+/, "", line)
      if (index(line, k ":") == 1) {
        val = substr(line, length(k) + 2)
        sub(/^[ \t]+/, "", val)
        sub(/[ \t]+#.*$/, "", val)
        sub(/[ \t]+$/, "", val)
        gsub(/^["\047]|["\047]$/, "", val)
        print val
        exit
      }
    }
    n >= 2 { exit }
  ' "$1"
}

body_no_fm() {
  awk '
    NR == 1 && $0 != "---" { body = 1 }
    !body && /^---$/ { n++; if (n == 2) body = 1; next }
    body { print }
  ' "$1"
}

extract_raw_prompt() {
  local file="$1"
  local extracted
  extracted="$(body_no_fm "$file" | awk '
    /^##[ \t]+[Pp]rompt[ \t]*$/ { in_sec = 1; next }
    in_sec && /^##[ \t]+/ { exit }
    in_sec && /^(```|~~~~)/ {
      if (!in_code) { fence = substr($0, 1, 3); in_code = 1; next }
      else if (substr($0, 1, 3) == fence) { exit }
    }
    in_code { print }
  ')"
  if [ -n "$extracted" ]; then
    printf '%s\n' "$extracted"
  else
    body_no_fm "$file" | awk '
      NF { started = 1 }
      started { print }
    '
  fi
}

find_prompt_file() {
  local dir="$1" query="$2" exact_only="${3:-0}" q_lower slug title f
  q_lower="$(printf '%s' "$query" | tr '[:upper:]' '[:lower:]')"
  q_lower="${q_lower%.md}"

  # 1. Exact slug match
  if [ -f "$dir/$q_lower.md" ]; then
    printf '%s\n' "$dir/$q_lower.md"
    return 0
  fi

  # 2. Case-insensitive slug or title match
  for f in "$dir"/*.md; do
    [ -f "$f" ] || continue
    slug="$(basename "$f" .md)"
    [ "$slug" = "README" ] && continue
    title="$(fm_field "$f" title)"
    if [ "$(printf '%s' "$slug" | tr '[:upper:]' '[:lower:]')" = "$q_lower" ] ||
       [ "$(printf '%s' "$title" | tr '[:upper:]' '[:lower:]')" = "$q_lower" ]; then
      printf '%s\n' "$f"
      return 0
    fi
  done

  if [ "$exact_only" -eq 1 ]; then
    printf 'Prompt not found (exact match required): %s (in %s)\n' "$query" "$dir" >&2
    return 1
  fi

  # 3. Substring match on slug or title (only if unambiguous)
  local matches=()
  for f in "$dir"/*.md; do
    [ -f "$f" ] || continue
    slug="$(basename "$f" .md)"
    [ "$slug" = "README" ] && continue
    title="$(fm_field "$f" title)"
    if printf '%s\n%s\n' "$slug" "$title" | grep -qiF "$q_lower"; then
      matches+=("$f")
    fi
  done

  if [ "${#matches[@]}" -eq 1 ]; then
    printf '%s\n' "${matches[0]}"
    return 0
  elif [ "${#matches[@]}" -gt 1 ]; then
    printf 'Ambiguous prompt "%s". Matches:\n' "$query" >&2
    for f in "${matches[@]}"; do
      printf '  - %s\n' "$(basename "$f" .md)" >&2
    done
    return 1
  fi

  printf 'Prompt not found: %s (in %s)\n' "$query" "$dir" >&2
  return 1
}

cmd="${1:-list}"
shift || true

case "$cmd" in
  source)
    resolve_source
    ;;

  set-source)
    create=0
    if [ "${1:-}" = "--create" ]; then
      create=1
      shift
    fi
    dir="${1:?usage: $0 set-source [--create] <dir>}"
    dir="$(expand_tilde "$dir")"
    if [ ! -d "$dir" ]; then
      if [ "$create" -eq 1 ]; then
        mkdir -p "$dir"
      else
        printf 'Directory does not exist: %s (pass --create to create it)\n' "$dir" >&2
        exit 1
      fi
    fi
    resolved="$(resolve_realpath "$dir")"
    mkdir -p "$(dirname "$CONFIG_FILE")"
    printf '%s\n' "$resolved" > "$CONFIG_FILE"
    printf 'Saved prompts source: %s -> %s\n' "$CONFIG_FILE" "$resolved"
    ;;

  list)
    filter="${1:-}"
    src_line="$(resolve_source)"
    src_dir="${src_line%%	*}"
    src_via="${src_line#*	}"
    printf 'SOURCE\t%s\t(%s)\n' "$src_dir" "$src_via"
    count=0
    for f in "$src_dir"/*.md; do
      [ -f "$f" ] || continue
      slug="$(basename "$f" .md)"
      [ "$slug" = "README" ] && continue
      title="$(fm_field "$f" title)"
      [ -n "$title" ] || title="$slug"
      domains="$(fm_field "$f" domains)"
      tags="$(fm_field "$f" tags)"
      desc="$(fm_field "$f" description)"
      row="$(printf '%s\t%s\t%s\t%s\t%s' "$slug" "$title" "$domains" "$tags" "$desc")"
      if [ -z "$filter" ] || printf '%s\n' "$row" | grep -qiF "$filter"; then
        printf '%s\n' "$row"
        count=$((count + 1))
      fi
    done
    if [ "$count" -eq 0 ]; then
      if [ -n "$filter" ]; then
        printf 'EMPTY\tNo prompts matching "%s"\n' "$filter"
      else
        printf 'EMPTY\tNo .md prompt files found in %s\n' "$src_dir"
      fi
    fi
    ;;

  show)
    name="${1:?usage: $0 show <name>}"
    src_line="$(resolve_source)"
    src_dir="${src_line%%	*}"
    file="$(find_prompt_file "$src_dir" "$name")"
    slug="$(basename "$file" .md)"
    title="$(fm_field "$file" title)"
    [ -n "$title" ] || title="$slug"
    domains="$(fm_field "$file" domains)"
    tags="$(fm_field "$file" tags)"
    desc="$(fm_field "$file" description)"
    author="$(fm_field "$file" author)"
    source_url="$(fm_field "$file" source)"
    printf '# %s (%s)\n' "$title" "$slug"
    [ -n "$desc" ] && printf '%s\n' "$desc"
    meta=""
    [ -n "$domains" ] && meta="${meta}domains: $domains"
    [ -n "$tags" ] && meta="${meta:+$meta | }tags: $tags"
    [ -n "$author" ] && meta="${meta:+$meta | }author: $author"
    [ -n "$source_url" ] && meta="${meta:+$meta | }source: $source_url"
    [ -n "$meta" ] && printf '%s\n' "$meta"
    printf 'file: %s\n\n' "$file"
    body_no_fm "$file"
    ;;

  raw)
    name="${1:?usage: $0 raw <name>}"
    src_line="$(resolve_source)"
    src_dir="${src_line%%	*}"
    file="$(find_prompt_file "$src_dir" "$name")"
    extract_raw_prompt "$file"
    ;;

  add)
    slug="${1:?usage: $0 add <slug> [--title T] [--description D] [--origin own|external|hybrid] [--author A] [--source URL] [--changes C] [--domains D] [--tags T] [--notes N] [--prompt TEXT] [--force]}"
    shift
    slug="${slug%.md}"
    if ! printf '%s' "$slug" | grep -Eq '^[a-z0-9][a-z0-9-]*$'; then
      printf 'Invalid slug "%s": use kebab-case (lowercase letters, digits, hyphens)\n' "$slug" >&2
      exit 1
    fi
    if [ "$slug" = "readme" ]; then
      printf 'Invalid slug "readme": reserved\n' >&2
      exit 1
    fi

    title="" description="" origin="own" author="" source_url="" changes=""
    domains="general" tags="" notes="" prompt_text="" has_prompt_arg=0 force=0

    while [ $# -gt 0 ]; do
      case "$1" in
        --title) title="${2:?missing value for --title}"; shift 2 ;;
        --description) description="${2:?missing value for --description}"; shift 2 ;;
        --origin) origin="${2:?missing value for --origin}"; shift 2 ;;
        --author) author="${2:?missing value for --author}"; shift 2 ;;
        --source) source_url="${2:?missing value for --source}"; shift 2 ;;
        --changes) changes="${2:?missing value for --changes}"; shift 2 ;;
        --domains) domains="${2:?missing value for --domains}"; shift 2 ;;
        --tags) tags="${2:?missing value for --tags}"; shift 2 ;;
        --notes) notes="${2:?missing value for --notes}"; shift 2 ;;
        --prompt) prompt_text="${2:?missing value for --prompt}"; has_prompt_arg=1; shift 2 ;;
        --force) force=1; shift ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; exit 1 ;;
      esac
    done

    case "$origin" in
      own|external|hybrid) ;;
      *) printf 'Invalid origin "%s": must be own, external, or hybrid\n' "$origin" >&2; exit 1 ;;
    esac

    if [ "$has_prompt_arg" -eq 0 ]; then
      if [ -t 0 ]; then
        printf 'Missing prompt text: pass --prompt "..." or pipe via stdin\n' >&2
        exit 1
      fi
      prompt_text="$(cat)"
    fi
    if [ -z "$prompt_text" ]; then
      printf 'Prompt text cannot be empty\n' >&2
      exit 1
    fi

    if [ -z "$title" ]; then
      title="$(printf '%s' "$slug" | awk -F- '{ for (i = 1; i <= NF; i++) printf "%s%s", (i > 1 ? " " : ""), toupper(substr($i, 1, 1)) substr($i, 2) }')"
    fi
    if [ -z "$description" ]; then
      description="$(printf '%s' "$prompt_text" | awk 'NF { sub(/^[ \t]+/, ""); print; exit }' | cut -c1-120)"
    fi

    src_dir="$(require_writable_source)"
    out="$src_dir/$slug.md"
    if [ -e "$out" ] && [ "$force" -eq 0 ]; then
      printf 'Prompt already exists: %s (pass --force to overwrite)\n' "$out" >&2
      exit 1
    fi

    fence='```'
    if printf '%s\n' "$prompt_text" | grep -q '```'; then
      fence='~~~~'
    fi

    {
      printf -- '---\n'
      printf 'title: %s\n' "$(yaml_scalar "$title")"
      printf 'description: %s\n' "$(yaml_scalar "$description")"
      printf 'metadata:\n'
      printf '  origin: %s\n' "$origin"
      [ -n "$author" ] && printf '  author: %s\n' "$(yaml_scalar "$author")"
      [ -n "$source_url" ] && printf '  source: %s\n' "$source_url"
      [ -n "$changes" ] && printf '  changes: %s\n' "$(yaml_scalar "$changes")"
      printf '  date: %s\n' "$(date +%Y-%m-%d)"
      printf '  domains: %s\n' "$domains"
      [ -n "$tags" ] && printf '  tags: %s\n' "$tags"
      printf -- '---\n\n'
      printf '## Prompt\n\n'
      printf '%stext\n' "$fence"
      printf '%s\n' "$prompt_text"
      printf '%s\n' "$fence"
      if [ -n "$notes" ]; then
        printf '\n## Notes\n\n%s\n' "$notes"
      fi
    } > "$out"

    maybe_reindex "$src_dir"
    printf 'Added prompt: %s\n' "$out"
    ;;

  remove|rm)
    name="${1:?usage: $0 remove <slug>}"
    src_dir="$(require_writable_source)"
    file="$(find_prompt_file "$src_dir" "$name" 1)"
    rm -- "$file"
    maybe_reindex "$src_dir"
    printf 'Removed prompt: %s\n' "$file"
    ;;

  *)
    printf 'Usage: %s {source|set-source [--create] <dir>|list [filter]|show <name>|raw <name>|add <slug> [opts]|remove <slug>}\n' "$0" >&2
    exit 1
    ;;
esac
