---
name: brainstorm
description: Stage 1 of 4. Use when the user wants to build or change something: classify the work, design it in dialogue, write an HTML spec with diagrams, get approval, hand to maktub:plan.
---

# Stage 1 of 4: brainstorm

Open every run with the line `Stage 1 of 4: brainstorm`. Set `P=${CLAUDE_PLUGIN_ROOT}`.

## 1. Context
Read docs/NOW.md and docs/PROJECT.html when present. Skim `git log --oneline -20`.

## 2. Classify, and say it
- `spike`: a feasibility question. Output is an answer, not code that is kept.
- `bounded`: a change to a flow that already exists in this repo.
- `architectural`: a new project or subsystem, or a change to how pieces fit together.
Heavier when in doubt.
Gate: "This looks <class>, which means <what it produces>. Agree?" Default: the heavier path.
Complexity found later moves the work up one class: say so and continue on the heavier path.

## 3. Spike
1. State the question and the probe in two or three sentences.
2. On a yes, investigate as cheaply as correctness allows.
3. Report a recommendation. Keep no code. Stop.

## 4. Bounded
1. Ask the questions that matter, one at a time.
2. Present the design in chat: approach, files touched, tests.
3. Gate: "Does this design look right? Yes, or what to change."
4. On a yes: implement in this session, failing test first, run the suite, commit. No spec, no plan. Stop.

## 5. Architectural: understand
1. Ask one question per message: purpose, users, constraints, success criteria. Multiple choice when possible.
2. Then present two or three approaches with trade-offs, recommendation first.

## 6. Architectural: design, one section per message
Order: architecture (describe the diagram in words: which boxes, which arrows), data flow, components, interfaces, error handling, testing.
Gate after each section: "Does this section look right?" Nothing proceeds without a yes.

## 7. Write the spec
1. Run `$P/scripts/new-spec <slug>`. It copies the template, sets title and date, prints the path and opens it.
2. Fill every section by id: goal, context, architecture, data-flow, components, interfaces, constraints, testing, out-of-scope, open-questions.
3. Diagram rules:
   - `#architecture` has a Mermaid figure.
   - A sequence diagram when there is a flow, a state diagram for a state machine, an entity diagram for a data model.
   - Real names on nodes. At most 25 nodes per diagram.
   - Every figure has a numbered figcaption that says what to look at.
4. `#constraints` is a numbered list of one-line rules with exact values.
5. `#open-questions` lists what is unresolved, or says `None`.
6. Mermaid and styling come from the template. Never add CSS or scripts.

## 8. Self-review the file
- No section empty.
- No placeholder words: TBD, TODO, "later", "appropriate".
- No two sections contradict each other.
- Each requirement reads one way only.
- The diagrams render: open the file; fix any diagram that fails.
Fix inline.

## 9. NOW.md
1. Create docs/NOW.md from `$P/templates/NOW.md` when missing.
2. Rewrite the Active table with one row for the spec: path, stage `designing`, current branch, today's date.
3. Commit the spec and NOW.md.

## 10. Approval
Gate: "Spec written at <path> and open in your browser. Approve it, or tell me what to change."
- On changes: edit, repeat step 8, ask again.
- On approval, only when `#open-questions` says None:
  1. Set `<meta name="spec-status" content="approved">` and the header status text.
  2. Set the NOW row's stage to `approved`.
  3. Commit.
  4. Invoke `maktub:plan` with the spec path.
