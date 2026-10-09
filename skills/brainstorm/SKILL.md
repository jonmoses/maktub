---
name: brainstorm
description: Stage 1 of 4. Use when the user wants to build or change something: classify the work, ask only the questions that matter, design it as HTML pages shown beside the conversation, get approval, hand to maktub:plan.
---

# Stage 1 of 4: brainstorm

Open every run with the line `Stage 1 of 4: brainstorm`. Set `P=${CLAUDE_PLUGIN_ROOT}`.

## Chat carries questions; pages carry everything else
After the context step, chat holds only questions and gates, one or two lines each.
Everything the user reads (approaches, trade-offs, designs, diagrams, the spec) is a page
opened beside the conversation with `$P/scripts/show <file>`: it splits the terminal, and
reloads the page when it is already open. Markdown pages go in `.maktub/notes/` (git-ignored);
show renders them. Never put a design, a section or a diagram description into chat.

## 1. Context
Read docs/NOW.md and docs/PROJECT.html when present. Skim `git log --oneline -20`.

## 2. Classify, silently
- `spike`: a feasibility question. Output is an answer, not code that is kept.
- `bounded`: a change to a flow that already exists in this repo.
- `architectural`: a new project or subsystem, or a change to how pieces fit together.
Heavier when in doubt. Decide alone: say `Class: <class>` on one line and continue. Never ask
whether the class is right. Complexity found later moves the work up one class: say so and continue.

## 3. Spike
1. Gate: the question and the probe in two or three sentences, then "Try it?"
2. On a yes, investigate as cheaply as correctness allows.
3. Write the findings and the recommendation to `.maktub/notes/<slug>-spike.md` and show it.
   Chat gets the one-line recommendation. Keep no code. Stop.

## 4. Bounded
1. Ask the questions that matter, one at a time.
2. Write the design to `.maktub/notes/<slug>-design.md`: approach, files touched, tests. Show it.
3. Gate: "Design is open beside this. Yes, or what to change?"
4. On a yes: implement in this session, failing test first, run the suite, commit. No spec, no plan. Stop.

## 5. Architectural: understand
1. Ask one question per message: purpose, users, constraints, success criteria. Multiple choice when possible.
2. Write `.maktub/notes/<slug>-approaches.md`: two or three approaches with trade-offs,
   recommendation first, each with a Mermaid sketch when a picture says it faster. Show it.
3. Gate: "Approaches are open beside this. A (recommended), B, or C?"

## 6. Architectural: design in the spec
The spec is the design. Write it whole, then iterate on the page, not in chat.
1. Run `$P/scripts/new-spec <slug>`. It copies the template, sets title and date, prints the path and shows it.
2. Fill every section by id: goal, context, architecture, data-flow, components, interfaces, constraints, testing, out-of-scope, open-questions.
3. Diagram rules:
   - `#architecture` has a Mermaid figure.
   - A sequence diagram when there is a flow, a state diagram for a state machine, an entity diagram for a data model.
   - Real names on nodes. At most 25 nodes per diagram.
   - Every figure has a numbered figcaption that says what to look at.
4. `#constraints` is a numbered list of one-line rules with exact values.
5. `#open-questions` lists what is unresolved, or says `None`.
6. Mermaid and styling come from the template. Never add CSS or scripts.

## 7. Self-review the file
- No section empty.
- No placeholder words: TBD, TODO, "later", "appropriate".
- No two sections contradict each other.
- Each requirement reads one way only.
- The diagrams render: show the file and look; fix any diagram that fails.
Fix inline.

## 8. NOW.md
1. Create docs/NOW.md from `$P/templates/NOW.md` when missing.
2. Set the spec's row in the Active table: path, stage `designing`, current branch, today's date. Other rows stay.
3. Commit the spec and NOW.md.

## 9. Approval
Run `$P/scripts/show <spec>` so the current version is beside the conversation.
Gate: "Spec at <path> is open beside this. Approve it, or say what to change."
- On changes: edit the spec, repeat step 7, show, ask again. Questions the change raises go to chat one at a time.
- On approval, only when `#open-questions` says None:
  1. Set `<meta name="spec-status" content="approved">` and the header status text.
  2. Set the NOW row's stage to `approved`.
  3. Commit.
  4. Invoke `maktub:plan` with the spec path.
