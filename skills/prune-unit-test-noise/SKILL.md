---
name: prune-unit-test-noise
description: >-
  Reviews uncommitted and branch-new unit tests, keeps signal that builds
  certainty in app behavior, and deletes noise (unlikely paths, boilerplate,
  fluff, performative mocks). Use when the user invokes
  /tm:prune-unit-test-noise, or asks to clean, prune, or keep only
  useful tests on the current branch.
disable-model-invocation: true
metadata:
  origin: own
  domains: coding
  tags: testing, cleanup
---

# Prune unit-test noise

Review the test cases in uncommitted changes and in commits new to this branch. Very critically sort each one into signal (builds certainty in how the application behaves) or noise (unlikely code paths, unlikely scenarios, boilerplate, fluff, performative coverage). Keep only signal.

Follow any repo rules about tests (`AGENTS.md`, `CLAUDE.md`, `.cursor/rules/`, contributing docs). Do not add new test files unless the human asked in the current message.

## Scope

1. Uncommitted test changes (`git status`, `git diff`).
2. Tests added or rewritten on this branch, compared to the branch it will merge into. Use the PR's base branch if there is one, otherwise the repo's default branch: `git diff "$(git merge-base HEAD <base>)"...HEAD`. If the base is unclear, ask.
3. Ignore tests this branch did not touch, unless a touched file only exists to support a noisy case you are deleting.

## Workflow

1. List changed test files (uncommitted + branch commits), using the repo's naming convention (`*.test.*`, `*.spec.*`, `test_*.py`, `*_test.go`, ...).
2. For each **case** (`it` / `test` / test function), classify **signal** or **noise**. Be harsh.
3. Show a short table: case name, signal/noise, one-line why (real-world harm vs mock theater).
4. Delete noise. Keep signal. Keep fixtures only if a kept test still needs them.
5. Run the remaining tests in the files you edited.

## Signal

A keeper answers: **what bad thing happens to a user, their data, or their money if this regresses?**

Examples: message sent to the wrong person, opted-out user still contacted, item shown in the wrong list or state, duplicate notification or charge, invalid webhook signature accepted, permission check bypassed.

Also signal: a cache or polling miss that leaves someone looking at stale or wrong state, even when the mechanism is internal.

## Noise (delete)

- Mock-only **"was called"** / call-count / cache-key wiring
- Unlikely paths and scenarios that do not change what users see or what data is stored
- Boilerplate, fluff, performative coverage
- Formatting helpers, label and mapping tables, styling math
- Unit tests that need live infrastructure (database, network) when the repo's unit tests normally don't
- An extra assertion that only proves typed fields were filled in

If a file exists only for noise you removed, delete the file.

## After

Stay local. Do not commit unless the human asked.
