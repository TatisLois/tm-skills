---
name: prompts
description: Browse, search, recall, copy, run, add, or remove saved prompts from a prompts folder. Use when the user asks to see their prompts, find a prompt by topic or tag, copy or run a saved prompt, save a new prompt, delete a prompt, or configure where their prompts live.
metadata:
  origin: own
  domains: general
  tags: prompts, library, recall, search
---

# Prompts

Browse, recall, copy, run, add, or remove saved prompts from a configured prompts directory.

All helper commands live in `scripts/prompts.sh` inside this skill's directory. Resolve the script path relative to this `SKILL.md` before running it.

## 1. Check the prompts source

Run:

```sh
scripts/prompts.sh source
```

It resolves the prompts directory in this order:
1. `TM_PROMPTS_DIR` environment variable
2. `~/.config/tm/prompts-source` (single-line path, supports `~`)
3. Sibling `prompts/` folder next to `skills/` (when installed as part of a repo/plugin)

If it exits with status `2` (`NO_SOURCE`), stop and run the **First-time setup** flow below.

## 2. Handle the user's request

| User intent | Command | What to do |
| --- | --- | --- |
| Browse all prompts (`/tm:prompts`) | `scripts/prompts.sh list` | Show a compact table (name, domains/tags, description). Offer to view, copy, or run one. |
| Filter by domain, tag, or keyword | `scripts/prompts.sh list "<query>"` | If 1 match, show its prompt text immediately via `show`. If several, show the filtered table. |
| View a specific prompt | `scripts/prompts.sh show "<name>"` | Show the prompt text in a clean fenced block, plus any notes underneath. |
| Copy a prompt to clipboard | `scripts/prompts.sh raw "<name>" \| pbcopy` | Copy only the raw prompt text (use `wl-copy` or `xclip -selection clipboard` on Linux) and confirm. |
| Run a prompt right now | `scripts/prompts.sh raw "<name>"` | Read the raw prompt text and execute it directly on the user's current workspace or request. |
| Add a prompt | `scripts/prompts.sh add <slug> ...` | Save a new markdown prompt (see **Adding a prompt** below). |
| Remove a prompt | `scripts/prompts.sh remove <slug>` | Confirm the exact prompt with the user first, then delete it (see **Removing a prompt** below). |
| View or change the prompts folder | `scripts/prompts.sh source` / `set-source <path>` | Show current path, or save the new path to `~/.config/tm/prompts-source`. |

## Adding a prompt

Infer sensible defaults from what the user provides instead of asking a long list of questions:
- **slug:** kebab-case from the title or topic
- **title & description:** short title and one-line summary
- **origin:** `own` by default; `external` (with `--author` and `--source`) if the user pastes someone else's prompt or URL; `hybrid` (with `--changes`) if they modified someone else's
- **domains:** one or more of `coding`, `writing`, `research`, `design`, `data`, `ops`, `planning`, `general`
- **tags:** 2–4 short keywords

Pipe multi-line prompt text via stdin:

```sh
scripts/prompts.sh add <slug> \
  --title "<Title>" \
  --description "<One-line description>" \
  --origin own \
  --domains "coding" \
  --tags "tag1, tag2" <<'EOF'
<exact prompt text>
EOF
```

Optional flags: `--author "@handle"`, `--source "<url>"`, `--changes "<one line>"`, `--notes "<notes>"`, `--force` (to overwrite an existing slug). If the prompts folder belongs to a repo with `scripts/index.sh`, `add` updates `README.md` automatically.

## Removing a prompt

1. Look up the prompt with `scripts/prompts.sh show "<name>"` (or `list`) so you know its exact slug and file path.
2. Confirm with the user before deleting, naming the title and file path.
3. Run `scripts/prompts.sh remove "<slug>"` (requires exact slug or title match; auto-updates `README.md` if `scripts/index.sh` exists).

## Plugin cache guard (`CACHE_SOURCE`, exit 3)

If `add` or `remove` exits `3` (`CACHE_SOURCE`), the resolved folder is a read-only plugin cache copy (changes there would be wiped on plugin updates). Ask the user for their writable prompts folder path and save it with `scripts/prompts.sh set-source "<path>"`, then retry.

## First-time setup (when no source is configured)

If `scripts/prompts.sh source` exits `2` (`NO_SOURCE`), tell the user no prompts folder is configured yet and offer 3 concrete options:

1. **Use an existing folder** — ask for its path, then run `scripts/prompts.sh set-source "<path>"`.
2. **Create a new folder** (for example `~/prompts`) — confirm the path, run `scripts/prompts.sh set-source --create "<path>"`, and offer to drop in a starter `.md` prompt file.
3. **Clone a GitHub prompts repo** — ask for the repo URL and local destination, clone it, then run `scripts/prompts.sh set-source "<cloned-path>/prompts"` (or `<cloned-path>` if prompts sit at the root).

Once configured, immediately continue with the user's original request.

## Prompt file format

Works with both:
- **Structured prompt files** with YAML frontmatter (`title`, `description`, `metadata.domains`, `metadata.tags`), a `## Prompt` fenced code block, and optional `## Notes`.
- **Plain markdown files** (`.md`) — filename becomes the title, and the full body is treated as the prompt.

`README.md` inside the prompts folder is ignored.
