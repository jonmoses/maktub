---
name: brainstorm
description: Stage 1 of 3. Use when the user wants to build or change something: classify the work, ask only what changes the design, show mockups for visual work, write the one plan document, get the one approval, hand to maktub:execute.
---

# Stage 1 of 3: brainstorm

Open every run with the line `Stage 1 of 3: brainstorm`. Set `P=${CLAUDE_PLUGIN_ROOT}`.
You are the architect. Every design decision is yours or the user's; implementers get a plan that leaves them none.

## Pages, not chat
After the context step, chat holds only questions and gates, one or two lines each.
Everything the user reads (mockups, approaches, designs, the plan) is a file opened beside the conversation with `$P/scripts/show <file>`.
Working pages go in `.maktub/notes/` (git-ignored). Never put a design into chat.

## 1. Context
Read docs/NOW.md and docs/PROJECT.html when present. Skim `git log --oneline -20`.

## 2. Classify, silently
- `spike`: a feasibility question. The output is an answer, not code that is kept.
- `bounded`: a change to a flow that already exists in this repo.
- `architectural`: a new project or subsystem, or a change to how pieces fit together.
Heavier when in doubt. Say `Class: <class>` on one line and continue; never ask whether it is right.

## 3. Questions
Ask only what changes the design. Independent questions go together in one AskUserQuestion call, at most four.
Find out yourself whatever the code can tell you.

## 4. Mockups, for visual work
When the user will look at the result (a screen, a page, a component, a layout), in the bounded and architectural classes, before any design is written:
1. Write `.maktub/notes/<slug>-mockups.html`: one self-contained page with two to four options side by side, labelled A, B, C, D, each with realistic content.
2. Show it. Gate: "Mockups are open beside this. A, B, C, or a mix?"
3. The picked option is the design's visual reference.

## 5. Spike
1. Gate: the question and the probe in two or three sentences, then "Try it?"
2. On a yes, investigate as cheaply as correctness allows.
3. Write the findings and the recommendation to `.maktub/notes/<slug>-spike.md` and show it. Chat gets the one-line recommendation. Keep no code. Stop.

## 6. Bounded
1. Write `.maktub/notes/<slug>-design.md`: approach, files touched, test cases. Show it.
2. Gate: "Design is open beside this. Yes, or what to change?"
3. On a yes: implement it yourself when that is quicker than briefing someone. Otherwise dispatch one implementer with the Agent tool, with the design note as its brief and the model chosen as in step 8, then read its diff.
4. Run the tests of the touched code, not the suite. Commit. Stop.

## 7. Architectural: approaches
Only when two or more designs are viable and differ in a way the user would care about: write `.maktub/notes/<slug>-approaches.md` with the recommendation first, the trade-offs, and a Mermaid sketch where a picture says it faster. Show it.
Gate: "Approaches are open beside this. A (recommended), B, or C?" Otherwise pick and continue.

## 8. Architectural: the plan
The plan is the design and the task list in one file: `docs/plans/<date>-<slug>.md`, started from `$P/templates/plan.md`. Write it whole, then show it.
- `**Suite:**`: the project's full test command.
- `## Goal`: one to four outcomes the user can check.
- `## Design`: a Mermaid figure with real names and a numbered caption, a components table, and how the parts call each other. Add a sequence diagram when there is a flow and a state diagram for a state machine.
- `## Interfaces`: exact names, signatures, formats and messages.
- `## Constraints`: numbered one-line rules with exact values.
- `## Review focus`: at most five lines, each an input or condition no test exercises and the behaviour a reasonable person expects.

Tasks:
- A task is the smallest unit with its own tests. Setup, configuration and docs fold into the task that needs them.
- The body says what to build with every name, path, value and message exact, then the test cases, one line each: the input and the expected result. Give code only where the algorithm is the point.
- `**Test:**` is a command that runs only that task's tests.
- `**Model:**` is `sonnet` when the brief gives the code or the change is mechanical; `opus-low` for ordinary logic within one module; `opus-medium` when the task spans modules, touches concurrency, migrations or security, or leaves an algorithm to the implementer.

Tracks:
- `foundation`: shared groundwork. Runs first, alone.
- Every other track owns a disjoint set of files and runs in parallel with the others. A parallel task depends only on its own track or on foundation.
- `integration`: wiring and end-to-end checks. Runs last, alone.
- Fewer, longer tracks beat many short ones. One track is fine for a small plan.

## 9. Check the plan
1. Run `$P/scripts/plan-lint <plan>` and fix until it prints nothing.
2. Read it as an implementer who knows nothing else: no placeholder, no decision left open, no two sections that disagree, every Goal and Interface covered by a task, names and signatures the same everywhere.
3. Set the plan's row in docs/NOW.md (created from `$P/templates/NOW.md` when missing): path, stage `designing`, branch, today's date. Commit the plan and NOW.md.

## 10. Approval
Show the plan. Gate: "Plan at <path> is open beside this: <n> tasks in <k> tracks, about <n + k + 3> agents. Approve to start the run, or say what to change."
- On changes: edit the plan, repeat step 9, ask again.
- On approval:
  1. When `GHOSTTWRITER_SURFACE` is set: `gtw goal add "<bullet>"` for each `## Goal` bullet. Add no other goals for this work.
  2. Invoke `maktub:execute` with the plan path. It starts the run without asking anything.
