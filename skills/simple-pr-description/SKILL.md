---
name: simple-pr-description
description: Write short PR descriptions in raw markdown with product benefit summary, key changes, and test steps. Use when the user asks for a PR description, PR body, pull request summary, or invokes /tm:simple-pr-description.
disable-model-invocation: true
metadata:
  origin: own
  domains: coding
  tags: git, pull-requests, writing
---

# PR Descriptions

Write a short PR description from the current branch/diff (or the change the user points at).

## Output format (required)

The **entire** assistant reply must be a single fenced code block of language `markdown` containing only the PR body.

Rules:

- Open with a ` ```markdown ` fence and close with ` ``` `
- Put **nothing** outside that fence — no intro, no outro, no “here’s the PR description”
- Inside the fence, use real markdown headings/bullets (the raw source people paste into GitHub)
- Do not nest extra fences inside

Exact shape of the reply:

````
```markdown
### description

<1–3 sentences>

### changes

- <key change>
- <key change>

### how to test

- <confirmation step>
- <confirmation step>
```
````

## Section rules

### description

- 1–3 sentences max
- Focus on product benefits (what improves for the user/product), not implementation trivia
- If the work was ported from agent chat, say so briefly

### changes

- Short bullets only
- Cover key changes and anything new
- Skip noise (formatting-only, drive-by refactors) unless that is the PR

### how to test

- Short bullets only
- Concrete checks someone can do to confirm the PR works
- Prefer user-facing paths over internal implementation details

## Style

- Keep the whole description short and scannable
- No fluff
- Prefer plain language over jargon
