<p align="center">
  <img src="assets/tm-banner.png" alt="TM — tiny machines. Teach your agent a new skill." width="720">
</p>

# tm — tiny machines

Like Pokémon TMs: each one teaches your agent a new skill.

My agent skills and prompts. Some I wrote, some I track from other people, and
some are other people's that I've changed. Skills use the
[Agent Skills](https://agentskills.io) format, so they work in Claude Code,
Codex, Cursor, and most other agents.

## Install

In Claude Code, install the repo as a plugin. Each skill then runs as `/tm:<skill>`.

```sh
claude plugin marketplace add TatisLois/tm-skills
claude plugin install tm@tm
```

In other agents, link a skill into the agent's skills folder. The name has no `tm:` there.

```sh
ln -s "$PWD/skills/<name>" ~/.codex/skills/<name>
```

To run a skill once without installing it, from a script or CI job:

```sh
scripts/run.sh the-point "summarize this diff"
```

It uses `claude -p` by default. Set `AGENT="codex exec"` to use Codex, or
`AGENT=cat` to print the prompt instead of running it.

## What's where

```
skills/<name>/SKILL.md   a skill, with optional scripts/, references/, assets/
prompts/<name>.md        standalone prompts (browse/add/remove via /tm:prompts)
template/                starting files for new skills and prompts
scripts/                 add, sync, index, run
assets/                  README banner
.claude-plugin/          makes the repo a Claude Code plugin named tm
```

A prompt becomes a skill when it needs extra files, or when the agent should
pick it up on its own.

## Describing a skill or prompt

Each file lists these under `metadata` at the top:

| Field     | What it says                               | Needed for        |
| --------- | ------------------------------------------ | ----------------- |
| `origin`  | `own`, `external`, or `hybrid` (theirs, changed by me) | everything |
| `author`  | who made it, as `"@handle"`                | external, hybrid  |
| `source`  | where it came from                         | external, hybrid  |
| `changes` | one line on what I changed                 | hybrid            |
| `domains` | what kind of work it's for, from the list below | everything   |
| `tags`    | any extra keywords                         | optional          |

Domains: `coding` · `writing` · `research` · `design` · `data` · `ops` ·
`planning` · `general` (works for anything)

Something can have more than one domain, which is why they aren't folders. The
index below lists each item under every domain it has.

## Keeping other people's skills up to date

When a skill is copied from GitHub, its `source` link records the exact version
it came from. The scripts use that to pull in later changes.

```sh
scripts/add.sh https://github.com/anthropics/skills/tree/main/skills/pdf   # copy a skill
scripts/sync.sh --check    # which skills are behind, and what changed upstream
scripts/sync.sh [name...]  # pull in the changes
```

Your own edits are kept. If you and the original author changed the same lines,
the file gets conflict markers and you pick what to keep. Check the result with
`git diff`.

`--check` fails when anything is behind, so it can run on a schedule in CI.
Things copied from tweets, gists, or blogs can't be synced.

## Index

Built by `scripts/index.sh`. Don't edit it by hand.

<!-- index:start -->

### coding

| Name | Kind | Origin | Tags | Description |
| --- | --- | --- | --- | --- |
| [Ruthless Simplify](prompts/ruthless-simplify.md) | prompt | external | refactoring, simplification, typescript | Make a vibe-coded codebase comprehensible again by questioning its abstractions and cutting branches and LOC 2-4x. |
| [api-and-interface-design](skills/api-and-interface-design/SKILL.md) | skill | external | api, interfaces, architecture, typescript | Guides stable API and interface design. |
| [code-review-diff-document](skills/code-review-diff-document/SKILL.md) | skill | hybrid | code-review, git, diff, documentation | Generate comprehensive, reviewer-ready code review documents from git diffs. |
| [prune-unit-test-noise](skills/prune-unit-test-noise/SKILL.md) | skill | own | testing, cleanup | Reviews uncommitted and branch-new unit tests, keeps signal that builds certainty in app behavior, and deletes noise (unlikely paths, boilerplate, fluff, performative mocks). |
| [simple-pr-description](skills/simple-pr-description/SKILL.md) | skill | own | git, pull-requests, writing | Write short PR descriptions in raw markdown with product benefit summary, key changes, and test steps. |

### design

| Name | Kind | Origin | Tags | Description |
| --- | --- | --- | --- | --- |
| [read-first](skills/read-first/SKILL.md) | skill | own | naming, direction, inspiration | Before committing to a direction on an open-ended creative or strategic question, go read real books and essays first, then propose directions that trace back to that reading. |

### general

| Name | Kind | Origin | Tags | Description |
| --- | --- | --- | --- | --- |
| [action-first](skills/action-first/SKILL.md) | skill | hybrid | ADHD, Output Style, Productivity, Formatting | Shape output for a reader with ADHD: lead with the next action, number multi-step work, restate state across turns, suppress tangents, give specific time estimates, make wins visible. |
| [prompts](skills/prompts/SKILL.md) | skill | own | prompts, library, recall, search | Browse, search, recall, copy, run, add, or remove saved prompts from a prompts folder. |
| [the-point](skills/the-point/SKILL.md) | skill | own | communication, plain-language | Restate the last message in plain human language, with no jargon. |

### planning

| Name | Kind | Origin | Tags | Description |
| --- | --- | --- | --- | --- |
| [read-first](skills/read-first/SKILL.md) | skill | own | naming, direction, inspiration | Before committing to a direction on an open-ended creative or strategic question, go read real books and essays first, then propose directions that trace back to that reading. |

### research

| Name | Kind | Origin | Tags | Description |
| --- | --- | --- | --- | --- |
| [read-first](skills/read-first/SKILL.md) | skill | own | naming, direction, inspiration | Before committing to a direction on an open-ended creative or strategic question, go read real books and essays first, then propose directions that trace back to that reading. |

### writing

| Name | Kind | Origin | Tags | Description |
| --- | --- | --- | --- | --- |
| [read-first](skills/read-first/SKILL.md) | skill | own | naming, direction, inspiration | Before committing to a direction on an open-ended creative or strategic question, go read real books and essays first, then propose directions that trace back to that reading. |

<!-- index:end -->
