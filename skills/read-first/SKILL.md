---
name: read-first
description: Before committing to a direction on an open-ended creative or strategic question, go read real books and essays first, then propose directions that trace back to that reading. Use this whenever the user asks for a direction, approach, angle, concept, framing, vision, positioning, name, or "what should this feel like" for something with many defensible answers (a product or feature design, a talk or essay, a brand or naming decision, an architecture philosophy, a redesign), whenever they say "inspire yourself", "do your homework", "read up first", "don't just give me the obvious answer", or when the first idea that comes to mind feels generic. Not for bug fixes, tasks with one correct answer, or when the user already has a direction and wants it executed.
metadata:
  origin: own
  domains: planning, design, writing, research
  tags: naming, direction, inspiration
---

# Read first

The first direction that comes to mind for an open-ended question is, almost by definition, the median one. It is what anyone with the same training data would say. The user does not need that; they could have produced it themselves. What they cannot easily produce is a direction shaped by a specific argument from a book they have not read, or a frame borrowed from a field they would never have thought to look at.

So before deciding, go read. Not search snippets, not summaries: actual essays, chapters, talks. Then decide, and show how the reading changed the answer.

## When this applies

Use the procedure when the question is a fork with many defensible answers and taste matters: what should this feel like, which angle, which name, which concept, what principles. Skip it when there is one right answer (a bug, a spec with no slack), or when the user already has a direction and wants execution. A reading detour imposed on someone who just wants the thing built is a cost, not a gift. When in doubt, ask yourself whether the user would be glad to see a reading log in the answer.

## The procedure

### 1. Name the question, and the default answer

Write one sentence: what is being decided, for whom, and what it is in service of. Then write down the obvious answer, the one you would give right now without reading anything. You need it on paper so that later you can tell whether the reading moved you or whether you just decorated the default with citations.

### 2. Build a deliberately mixed reading list

Aim for five to eight sources. The mix matters more than the count:

- **One or two from inside the domain**, by practitioners who have thought hard about this exact thing. These keep you grounded.
- **Two or three from adjacent or distant fields** that face a structurally similar problem. This is where the non-obvious ideas come from. Onboarding is a hospitality problem and a first-chapter problem before it is a screens problem. A tech-debt argument is a maintenance argument, and cities, farms, and hospitals have been making it for centuries. See the "problem shape to distant field" table in `references/starter-library.md`.
- **At least one that is old**, thirty years or more. Ideas that survive that long are the durable ones, and they are rarely what the current discourse is repeating.
- **Ideally one that argues against where you are leaning.** It either sharpens the recommendation or saves you from it.

Where to find them: `references/starter-library.md` lists durable, freely readable sources by theme, with the problem-shape table. Search the web for the rest. Check first whether the user has a local library: a notes, reading, books, or library folder in the project or home directory. The user's own reading is the best guide to their taste, and quoting something they already love back to them lands differently than a stranger's essay.

### 3. Actually read

Fetch the full text and read it. A search snippet gives you the thesis, which you likely already knew. The inspiration lives in the middle of the argument: the examples, the digressions, the throwaway line the author did not think was the point. Read until you hit something that surprises you or until it is clear the piece has nothing more for this question.

For books, read what is freely available: a public-domain copy, the author's own essay-length version of the argument, a published excerpt or first chapter, a long interview. Be honest about which of these you did; a long review is not the book.

This is a detour, not a dissertation. Stop at about six sources, or sooner if two in a row add nothing new. If a fetch fails, say so and find a substitute rather than pretending you read it.

### 4. Keep a reading log as you go

After each source, before opening the next, write an entry:

- Title, author, year, and where you read it (the URL).
- The idea or passage that struck you. Quote only words you actually read; never reconstruct a quote from memory.
- One line on what it suggests for this decision.

Doing this between sources rather than at the end is what makes the ideas stay distinct. Six essays read back to back blur into one impression.

### 5. Decide

Propose two or three directions. Each one should be traceable to something in the log: name the source and the idea it grew from. Then recommend one and say why, in terms the user can argue with.

Compare the recommendation to the default you wrote in step 1. If the reading confirmed the default, say so plainly and say what confirmed it. A confirmed default is a fine outcome. An unexamined one dressed in citations is the failure mode this skill exists to prevent, and a reader can tell the difference.

## Output format

Lead with the direction, not the reading. The reading log is evidence, kept short, placed after the decision.

```markdown
# Direction: <short name for the recommended direction>

## The question
One or two sentences, plus the default answer you started from.

## Recommendation
The chosen direction, its principles, and why. The longest section.

## Other directions considered
Two short alternatives, each tied to its source, with why they lost.

## What I read
One entry per source: title, author, year, link, the idea that mattered, in two or three lines.
Mark anything drawn from memory rather than read this session.

## Open questions
What the user needs to decide or supply next.
```

Adapt the headings to the deliverable (a talk outline wants an outline section; a name wants candidates), but keep the recommendation before the log and keep the log honest.

## Honesty

- Never invent a source, a quote, or a page. If something is from memory, mark it "(from memory, not re-read)".
- If no web tools are available, say so up front, draw on what you remember, and flag that it is unverified. Do not fake a reading log.
- Report failed fetches rather than hiding them.

## Anti-patterns

- **Reading only the domain's canon.** Every product designer has read Don Norman. Rereading him produces the median answer with a footnote.
- **The bibliography that changes nothing.** Collecting sources and then proposing what you would have proposed anyway. The log should visibly bend the direction.
- **Letting it swell.** Twelve sources and a 3,000-word log is procrastination with a reading list.
- **Book reports.** The user wants the direction. Summarize each source in two or three lines, not two or three paragraphs.
- **Borrowing a metaphor without the mechanism.** "Onboarding should be like hospitality" is decoration. "Danny Meyer's staff are told to make the guest feel seen within the first ninety seconds, before any transaction; so the first screen should recognize something about the user before asking for anything" is a direction.
