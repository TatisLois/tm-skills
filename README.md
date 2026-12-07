<p align="center">
  <img src="assets/tm-banner.png" alt="TM: tiny machines. Teach your agent a new skill." width="720">
</p>

# tm: tiny machines

My day-to-day skills and prompts for coding agents. Some I wrote, some I track from others, and a few I've tweaked to fit how I work.

## Setup

### Copy this and give it to your agent

```text
Install the skills from https://github.com/TatisLois/tm-skills globally on this machine:
- In Claude Code, add the marketplace and install the tm@tm plugin so skills run as /tm:<skill>.
- For Cursor and Codex, clone the repo (if not already cloned) and symlink each folder in skills/ into ~/.agents/skills/, ~/.cursor/skills/, and ~/.codex/skills/.
- Point ~/.config/tm/prompts-source at the repo's prompts/ folder so /tm:prompts works live.
```

### Or install manually

**Claude Code** (runs every skill as `/tm:<skill>`):

```sh
claude plugin marketplace add TatisLois/tm-skills
claude plugin install tm@tm
```

**Cursor / Codex / other agents:**

```sh
git clone https://github.com/TatisLois/tm-skills.git ~/code/tm-skills
for s in ~/code/tm-skills/skills/*; do
  name="$(basename "$s")"
  ln -sfn "$s" ~/.agents/skills/"$name"
  ln -sfn ../../.agents/skills/"$name" ~/.cursor/skills/"$name"
  ln -sfn ../../.agents/skills/"$name" ~/.codex/skills/"$name"
done
```

## Skills

<!-- index:start -->

| Skill | Description |
| --- | --- |
| [`/tm:action-first`](skills/action-first/SKILL.md) | Shape output for a reader with ADHD: lead with the next action, number multi-step work, restate state across turns, suppress tangents, give specific time estimates, make wins visible. |
| [`/tm:api-and-interface-design`](skills/api-and-interface-design/SKILL.md) | Guides stable API and interface design. |
| [`/tm:code-review-diff-document`](skills/code-review-diff-document/SKILL.md) | Generate comprehensive, reviewer-ready code review documents from git diffs. |
| [`/tm:deslop`](skills/deslop/SKILL.md) | Remove AI-generated code slop and clean up code style |
| [`/tm:prompts`](skills/prompts/SKILL.md) | Browse, search, recall, copy, run, add, or remove saved prompts from a prompts folder. |
| [`/tm:prune-unit-test-noise`](skills/prune-unit-test-noise/SKILL.md) | Reviews uncommitted and branch-new unit tests, keeps signal that builds certainty in app behavior, and deletes noise (unlikely paths, boilerplate, fluff, performative mocks). |
| [`/tm:read-first`](skills/read-first/SKILL.md) | Before committing to a direction on an open-ended creative or strategic question, go read real books and essays first, then propose directions that trace back to that reading. |
| [`/tm:simple-pr-description`](skills/simple-pr-description/SKILL.md) | Write short PR descriptions in raw markdown with product benefit summary, key changes, and test steps. |
| [`/tm:the-point`](skills/the-point/SKILL.md) | Restate the last message in plain human language, with no jargon. |

### Prompts

| Prompt | Description |
| --- | --- |
| [Ruthless Simplify](prompts/ruthless-simplify.md) | Make a vibe-coded codebase comprehensible again by questioning its abstractions and cutting branches and LOC 2-4x. |

<!-- index:end -->

---

Maintaining this repo (adding, syncing, and indexing skills or prompts): see [AGENTS.md](AGENTS.md).
