---
name: plan
description: Stage 2 of 4. Use when an approved HTML spec exists: write the markdown plan with tracks and exact interfaces, lint it, present it with the engine choice, hand to maktub:execute.
---

# Stage 2 of 4: plan

Open every run with the line `Stage 2 of 4: plan`. Set `P=${CLAUDE_PLUGIN_ROOT}`.
Input: the spec path. If its `spec-status` is not `approved`, stop and say to run `maktub:brainstorm` first.

## 1. Read the spec
By section id, in this order: goal, constraints, interfaces, components, data-flow, testing, architecture.
Note every exact value: names, signatures, paths, limits, messages.

## 2. File structure first
A table of every file to create or modify and its one responsibility.
Small files with one purpose. Files that change together live together.

## 3. Tasks
A task is the smallest unit that carries its own test cycle and is worth a fresh reviewer.
Setup, configuration and docs fold into the task that needs them.
Each task has:
- `**Track:**`, `**Depends on:**`, `**Files:**` (Create, Modify, Test bullets with exact paths).
- `**Interfaces:**` with Produces and Consumes bullets; every name in backticks, with its signature.
- Step 1: the failing test, exact code.
- Step 2: the command to run it and the exact expected failure.
- Step 3: implement. Code when the algorithm is the point or the implement tier is cheap; otherwise a description using the Interface names.
- Step 4: run the tests, expect pass.
- Step 5: commit, with the exact message.

## 4. Tracks
- `foundation`: shared groundwork. Runs first, alone.
- Every other track owns a disjoint set of files and runs in parallel with the others.
- `integration`: wiring, docs, end-to-end checks. Runs last, alone.
- A parallel task depends only on its own track or on foundation.
- Each track's first task consumes only foundation interfaces.
- Fewer, longer tracks beat many short ones. One track is fine for a small plan.

## 5. Write the plan
Path: `docs/plans/<spec date>-<slug>.md`, started from `$P/templates/plan.md`.
1. `**Spec:**` and `**Branch:**` lines. Branch is `<slug>` unless the repo has a convention.
2. `## Constraints`: the spec's `#constraints` copied verbatim, one per line.
3. `## Review focus`: at most five lines. Each names an input or condition the spec implies but no test exercises, and the behaviour a reasonable person expects. Pin each one to a task's test.
4. `## Tracks` table, then the graph markers `<!-- graph:start -->` and `<!-- graph:end -->`.
5. The tasks.

## 6. Lint
Run `$P/scripts/plan-graph <plan>`, then `$P/scripts/plan-lint <plan>`. Fix every finding. Repeat until the lint prints nothing.

## 7. Self-review against the spec
- Every requirement in goal, interfaces, components and testing maps to a task.
- Names and signatures agree across tasks.
- Every Review focus line has its test in a task.
Fix inline.

## 8. NOW.md
Rewrite docs/NOW.md: the spec's row becomes the plan's row, stage `planned`. Commit the plan and NOW.md.

## 9. Gate
Run `$P/scripts/show <plan>`: the plan opens rendered beside the conversation. Then one message with:
- The plan path and `plan-lint: clean`.
- The Tracks table and the task count.
- Agent estimate: about 2.5 × tasks + 4.
- Engine: `Engine B` (concurrent tracks, journaled, resumable) is the default. `Engine A` when the plan has three or fewer tasks or the Workflow tool is unavailable.
Ask: "Review the plan. Execute with Engine B, Engine A, or change something?"
On a choice, invoke `maktub:execute` with the plan path and the engine.
