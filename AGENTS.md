# Working in this repo

This repo (`tm` — tiny machines) holds personal, tracked (`external`), and extended (`hybrid`) agent skills and prompts. `CLAUDE.md` symlinks here.

## Layout

```text
skills/<name>/SKILL.md   agent skills (optional scripts/, references/, assets/)
prompts/<slug>.md        standalone prompts
template/                starters for new skills and prompts
scripts/                 add.sh, sync.sh, index.sh, run.sh, lib.sh
.claude-plugin/          Claude Code plugin + marketplace manifest (prefix: tm:)
```

A prompt becomes a skill when it needs supporting files or should trigger automatically from its `description`.

## Naming & metadata

- **Names:** kebab-case (`simple-pr-description`), matching folder/file name and frontmatter `name` (skills) or slug (prompts). Never add a `tm-` prefix — the Claude Code plugin adds `tm:`.
- **Metadata fields** (under `metadata:` in frontmatter):
  - `origin`: `own`, `external`, or `hybrid`
  - `author`: `"@handle"` (`external`, `hybrid`)
  - `source`: GitHub tree URL with pinned commit SHA or original link (`external`, `hybrid`)
  - `changes`: one line on local modifications (`hybrid`)
  - `domains`: comma-separated from `coding`, `writing`, `research`, `design`, `data`, `ops`, `planning`, `general`
  - `tags`: optional comma-separated keywords

## Working with skills

- **New skill you wrote:** copy `template/SKILL.md` to `skills/<name>/SKILL.md`. Keep `SKILL.md` under ~500 lines; move detail into `references/`.
- **Track a skill from GitHub:** run `scripts/add.sh <github tree url>` — copies the folder, pins the exact commit SHA in `source`, and scaffolds missing `metadata` fields.
- **Check / pull upstream updates:**
  ```sh
  scripts/sync.sh --check    # list stale external/hybrid skills
  scripts/sync.sh [name...]  # 3-way merge upstream changes around local edits
  ```
- **Origin discipline:** only fix typos in `external` items. Any substantive edit makes it `hybrid` — update `origin: hybrid` and add `changes:`. Never hand-edit the commit SHA in a GitHub `source` URL (`sync.sh` owns it).
- **Run a skill once without installing:** `scripts/run.sh <name> [request]` (uses `claude -p`; override with `AGENT="codex exec"` or `AGENT=cat`).

## Working with prompts

Use the bundled helper in `skills/prompts/scripts/prompts.sh` (or copy `template/PROMPT.md` by hand):

```sh
# Browse, search, view, or get raw text
skills/prompts/scripts/prompts.sh list [filter]
skills/prompts/scripts/prompts.sh show <name>
skills/prompts/scripts/prompts.sh raw <name>

# Add a prompt (pipes prompt body via stdin; auto-runs scripts/index.sh)
skills/prompts/scripts/prompts.sh add <slug> \
  --title "<Title>" \
  --description "<One-line description>" \
  --origin own --domains "coding" --tags "a, b" <<'EOF'
<prompt text>
EOF

# Remove a prompt (requires exact slug or title; auto-runs scripts/index.sh)
skills/prompts/scripts/prompts.sh remove <slug>

# View or change the active prompts folder (~/.config/tm/prompts-source)
skills/prompts/scripts/prompts.sh source
skills/prompts/scripts/prompts.sh set-source [--create] <dir>
```

Never write prompts into a Claude/Cursor plugin cache copy — `prompts.sh` guards against this (`CACHE_SOURCE`) and requires a writable folder via `set-source` or `TM_PROMPTS_DIR`.

## After any change

1. Run `scripts/index.sh` after adding, removing, renaming, or recategorizing any skill or prompt (regenerates the `README.md` index).
2. Run `claude plugin validate .` if you changed `.claude-plugin/` or added/renamed a skill.
3. If installed globally on this machine:
   - Refresh Claude Code plugin after skill/manifest edits: `claude plugin uninstall tm@tm && claude plugin install tm@tm`
   - Symlink any new skill into `~/.agents/skills/<name>`, `~/.cursor/skills/<name>`, and `~/.codex/skills/<name>` (skip `~/.claude/skills` so Claude Code doesn't show unprefixed duplicates).
