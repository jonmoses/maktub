# Lean Maktub: implementation plan

**Spec:** docs/specs/2026-11-14-lean-maktub.html
**Branch:** lean-maktub

## Constraints
1. `cat skills/*/SKILL.md contracts/*.md | wc -c` is at most 18,000.
2. `cat skills/*/SKILL.md contracts/*.md workflows/engine.js scripts/* templates/* | wc -c`, excluding `scripts/__pycache__`, is at most 50,000.
3. `workflows/engine.js` is at most 80 lines and 7,000 bytes.
4. Line budgets: brainstorm 110, execute 50, ship 45, debug 25, implementer 40, reviewer 40, integrator 20, `templates/plan.md` 60.
5. `tests/budget` enforces constraints 1 to 4 and fails when `skills/plan`, `contracts/adjudicator.md`, `scripts/new-spec`, `scripts/plan-graph` or `templates/spec.html` exists.
6. No skill, contract or engine prompt tells a task agent to run the full suite. Only a dispatch with a `Suite:` line does, and only the branch reviewer and the branch fixer receive one.
7. `maxTracks` is 2 when the argument is absent.
8. The only agent on Fable is the branch reviewer.
9. Between the owner's approval of the plan and the Workflow call, no skill asks the owner anything.
10. The plugin ships no hooks, and no skill contains CSS.
11. Skills name no engine other than `workflows/engine.js`, and the words "Engine A" and "Engine B" appear nowhere under `skills/`.
12. `scripts/show` works without `gtw` exactly as it does today.
13. Scripts use the Python standard library and bash only.
14. `tests/run` passes.
15. The work is done on a branch in its own worktree; `master`, which the installed plugin loads in place, changes only at the merge.

## Review focus
- The tests run inside a Ghosttwriter terminal, where `GHOSTTWRITER_SURFACE` is set and a real `gtw` is on PATH: no test opens a real pane. Pinned to Task 4's `pick` change and its `MAKTUB_NO_OPEN` case.
- A relaunch with every task in `done`, every reviewed track in `reviewed` and `merged: true`: the engine calls only `branch review`. Pinned to Task 3's relaunch case.
- A plan with only a foundation track: no setup agent, no track review, no integrator, one branch review. Pinned to Task 3's single-track case.
- A `## Goal` section that holds a fenced block with lines starting `- `: goals come from prose bullets only. Pinned to Task 2's `fenced` case in `tests/t-planlib.sh`.
- A plan with no `## Constraints` section: the brief is the task alone and ends with the task's last line. Pinned to Task 2's `many.md` case in `tests/t-task-brief.sh`.

## Tracks
| Track | Tasks | Runs |
|---|---|---|
| foundation | 1, 2 | first, alone |
| engine | 3 | in parallel |
| show | 4 | in parallel |
| integration | 5 | last, alone |

<!-- graph:start -->
```mermaid
flowchart LR
  subgraph foundation["foundation"]
    T1["1 Skills and contracts for three stages"]
    T2["2 Plan format with Suite, Goal, Model and Test"]
  end
  subgraph engine["engine"]
    T3["3 The thin engine"]
  end
  subgraph show["show"]
    T4["4 show opens pages in the Ghosttwriter side pane"]
  end
  subgraph integration["integration"]
    T5["5 Final budgets, README and plugin description"]
  end
  T1 --> T2
  T1 --> T5
  T3 --> T5
```
<!-- graph:end -->

## Task 1: Skills and contracts for three stages

**Track:** foundation
**Depends on:** none
**Files:**
- Modify: skills/brainstorm/SKILL.md
- Modify: skills/execute/SKILL.md
- Modify: skills/ship/SKILL.md
- Modify: skills/debug/SKILL.md
- Modify: contracts/implementer.md
- Modify: contracts/reviewer.md
- Modify: contracts/integrator.md
- Modify: tests/budget
- Modify: tests/templates
- Test: tests/t-skills.sh
- Test: tests/t-contracts.sh
- Test: tests/t-integration.sh
- Test: tests/t-show.sh
**Interfaces:**
- Produces: `tests/budget` with the helper `bytes` (label, limit, files)
- Consumes: none

Every file text below is final. Copy it byte for byte; do not reword it.

- [ ] **Step 1: Write the failing tests**

Replace `tests/t-skills.sh` with:
`````bash
#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
stage() { case $1 in brainstorm) echo 1;; execute) echo 2;; ship) echo 3;; esac; }
for d in skills/*/; do
  s=$(basename "$d"); f=$d/SKILL.md; body=$(cat "$f" 2>/dev/null)
  [ -f "$f" ]; assert_eq 0 $? "$s: SKILL.md exists"
  assert_eq "---" "$(head -1 "$f" 2>/dev/null)" "$s: frontmatter opens"
  assert_contains "$(sed -n '2,6p' "$f" 2>/dev/null)" "name: $s" "$s: name matches the directory"
  assert_contains "$(sed -n '2,6p' "$f" 2>/dev/null)" "description: " "$s: has a description"
  assert_not_contains "$body" "<style" "$s: no CSS"
  assert_not_contains "$body" "{--" "$s: no CSS variables"
  assert_not_contains "$body" "hooks.json" "$s: no hooks"
  assert_not_contains "$body" "whole suite" "$s: never asks for the whole suite"
  assert_not_contains "$body" "Engine A" "$s: one engine"
  assert_not_contains "$body" "Engine B" "$s: one engine"
  assert_not_contains "$body" "maktub:plan" "$s: no plan stage"
  k=$(stage "$s")
  [ -z "$k" ] || assert_contains "$body" "Stage $k of 3" "$s: opens with its stage"
done
assert_eq "brainstorm debug execute ship" "$(ls skills | tr '\n' ' ' | sed 's/ $//')" "four skills, no plan skill"
b=$(cat skills/brainstorm/SKILL.md)
for w in spike bounded architectural Mockups "two to four options" AskUserQuestion scripts/show scripts/plan-lint templates/plan.md '**Model:**' '**Test:**' '**Suite:**' opus-medium foundation "Review focus" "gtw goal add" "Approve to start the run" maktub:execute; do
  assert_contains "$b" "$w" "brainstorm: mentions $w"
done
assert_not_contains "$b" "Agree?" "brainstorm: never asks the user to confirm the class"
assert_not_contains "$b" "new-spec" "brainstorm: no separate spec"
x=$(cat skills/execute/SKILL.md)
for w in scripts/plan-lint scripts/workspace "scripts/tracks <plan> --briefs" workflows/engine.js maktub:engine progress.md resumeFromRunId "done:" "reviewed:" "merged:" "answers:" "gtw note" "gtw goal done" "Ship: merge, PR, or not yet?" maktub:ship; do
  assert_contains "$x" "$w" "execute: mentions $w"
done
for w in Proceed constraints.md adjudicator fixCap task-brief "models:"; do
  assert_not_contains "$x" "$w" "execute: no $w"
done
s=$(cat skills/ship/SKILL.md)
for w in PROJECT.html NOW.md BACKLOG.md templates/project.html "git rm" "same commit" "gh pr create" "worktree remove" "worktree prune" 'gtw note ""' "gtw status done"; do
  assert_contains "$s" "$w" "ship: mentions $w"
done
assert_not_contains "$s" "90 days" "ship: no prune list"
d=$(cat skills/debug/SKILL.md)
assert_contains "$d" "failing test" "debug: fix with a failing test first"
assert_contains "$d" "hypothesis" "debug: one hypothesis"
assert_contains "$d" "the tests of every file you touched" "debug: tests the touched code"
report
`````

Replace `tests/t-contracts.sh` with:
`````bash
#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
assert_eq "implementer.md integrator.md reviewer.md" "$(ls contracts | tr '\n' ' ' | sed 's/ $//')" "three contracts, no adjudicator"
for c in implementer reviewer integrator; do
  f=contracts/$c.md
  assert_contains "$(cat "$f" 2>/dev/null)" "You never dispatch subagents." "$c: no subagents line"
  assert_contains "$(tail -8 "$f" 2>/dev/null)" '```json' "$c: ends with the return block"
done
i=$(cat contracts/implementer.md)
for w in '"DONE|BLOCKED|NEEDS_CONTEXT"' '"deviations"' 'git rev-parse HEAD' 'never the full suite' 'Suite:' 'Findings:' 'Task N: ' 'write no report file'; do
  assert_contains "$i" "$w" "implementer: $w"
done
for w in DONE_WITH_CONCERNS constraints.md '"report"' '"concerns"'; do assert_not_contains "$i" "$w" "implementer: no $w"; done
r=$(cat contracts/reviewer.md)
for w in '"plan_conflict"' '"suite"' 'Range:' 'Briefs:' 'Suite:' 'Fixed after track reviews'; do
  assert_contains "$r" "$w" "reviewer: $w"
done
for w in cannot_verify minor strengths verdicts "Findings file"; do assert_not_contains "$r" "$w" "reviewer: no $w"; done
g=$(cat contracts/integrator.md)
assert_contains "$g" '"conflicts"' "integrator conflicts"
assert_contains "$g" "You run no tests" "integrator runs no tests"
assert_not_contains "$g" '"suite"' "integrator returns no suite"
tests/budget | grep -q 'over budget: contracts' && assert_eq 0 1 "a contract is over budget"
report
`````

Replace `tests/budget` with:
`````bash
#!/usr/bin/env bash
# Line and byte budgets from the design's constraints, and the files that must stay deleted.
cd "$(dirname "$0")/.." || exit 2
fail=0
check() {
  if [ ! -f "$1" ]; then echo "missing: $1"; fail=1; return; fi
  local n; n=$(wc -l < "$1" | tr -d ' ')
  if [ "$n" -gt "$2" ]; then echo "over budget: $1 has $n lines, budget $2"; fail=1; else echo "ok: $1 $n/$2 lines"; fi
}
bytes() { # label limit files...
  local label=$1 limit=$2 total; shift 2
  total=$(cat "$@" 2>/dev/null | wc -c | tr -d ' ')
  if [ "$total" -gt "$limit" ]; then echo "over budget: $label total $total bytes, limit $limit"; fail=1; else echo "ok: $label total $total bytes, limit $limit"; fi
}
check skills/brainstorm/SKILL.md 110
check skills/execute/SKILL.md 50
check skills/ship/SKILL.md 45
check skills/debug/SKILL.md 25
check contracts/implementer.md 40
check contracts/reviewer.md 40
check contracts/integrator.md 20
check workflows/engine.js 120
bytes "skills and contracts" 18000 skills/*/SKILL.md contracts/*.md
for gone in skills/plan contracts/adjudicator.md scripts/new-spec scripts/plan-graph templates/spec.html; do
  if [ -e "$gone" ]; then echo "should be deleted: $gone"; fail=1; fi
done
if [ -e hooks/hooks.json ]; then echo "hooks/hooks.json exists; the plugin ships no hooks"; fail=1; fi
exit $fail
`````

Edit `tests/templates`:
1. Change the comment on line 2 to `# Structure of the templates; no CSS outside templates/.`
2. Delete the line that starts `ids=`, the whole `check_spec() { ... }` function, the line `check_spec templates/spec.html`, and the line that starts `for f in docs/specs/*.html`.
3. In the line `for f in templates/spec.html templates/project.html templates/view.html docs/PROJECT.html; do`, remove `templates/spec.html`.

Edit `tests/t-integration.sh`:
1. Replace the four lines from `plan=docs/plans/2026-10-08-maktub-v1.md` to the line that ends `"this plan's graph is the generated one"` with these two:
```bash
plan=tests/fixtures/valid.md
out=$(python3 scripts/plan-lint "$plan"); assert_eq 0 $? "the valid fixture lints clean: $out"
```
2. Replace the line that starts `rm -rf scripts/__pycache__;` with:
```bash
rm -rf scripts/__pycache__; python3 scripts/plan-lint "$plan" >/dev/null; python3 scripts/tracks "$plan" >/dev/null
```

Edit `tests/t-show.sh`: delete the one line that contains `scripts/new-spec`.

- [ ] **Step 2: Run them, expect failure**
Run: `tests/run`  Expected: `t-skills.sh` fails on "four skills, no plan skill" and on "opens with its stage"; `t-contracts.sh` fails on "three contracts, no adjudicator"; `tests/budget` prints `should be deleted: skills/plan`.

- [ ] **Step 3: Implement**

Replace `skills/brainstorm/SKILL.md` with:
`````markdown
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
`````

Replace `skills/execute/SKILL.md` with:
`````markdown
---
name: execute
description: Stage 2 of 3. Use when a plan is approved: launch the Workflow engine without asking, decide any halt, verify the final fix, then present the ship gate and hand to maktub:ship.
---

# Stage 2 of 3: execute

Open every run with the line `Stage 2 of 3: execute`. Input: the plan path. Set `P=${CLAUDE_PLUGIN_ROOT}`.
The plan was approved, so nothing here asks the user before the run starts.

## 1. Set up
1. `$P/scripts/plan-lint <plan>` must print nothing. Otherwise return to `maktub:brainstorm`.
2. `branch` is the plan's `**Branch:**` line. `WS=$($P/scripts/workspace <plan>)`.
3. If `git worktree list` has no `$WS/wt/plan`: `git worktree add $WS/wt/plan -b <branch>` (no `-b` when the branch exists). From here on the plan is the copy inside `$WS/wt/plan`.
4. `$WS/progress.md` is the ledger. When missing, create it with `# maktub ledger: <plan>` and `base: <git -C $WS/wt/plan rev-parse HEAD>`.
5. `T=$($P/scripts/tracks <plan> --briefs)`.
6. `agentType`: the agent in `~/.claude/agents/*.md` whose description names this repo, else null.
7. Set the plan's NOW row to stage `executing` and commit it on the plan branch.

## 2. Launch
Call the Workflow tool with `name: maktub:engine` (when the name is not found, `scriptPath: $P/workflows/engine.js`) and these args, every path absolute:
`{plan, worktree: $WS/wt/plan, branch, base, pluginRoot: $P, suite: T.suite, tracks: T.tracks, agentType}`
Add `maxTracks` only when the user has said this machine can run more than two tracks at once.
Append `run: <id>` to the ledger.

## 3. When the run returns
Append to the ledger one line per task (`Task N: <status> <commits>`), per review (`Track <name>: reviewed, <k> findings, fixed in <commits>`) and per halt (`Halted: <track> <task>: <question>`), then `Merged` and `Branch review: <status>` when present.

A halt is yours to decide:
- Answer from the plan when the plan settles it. When the plan was wrong, amend it and commit.
- Ask the user only for a decision that is theirs. Gate: the track, the task and the exact question. When `GHOSTTWRITER_SURFACE` is set, also `gtw note "<question>"`.
- A `setup` halt: run `$P/scripts/tracks <plan> --create` in `$WS/wt/plan`.
- `merge.status` is `conflict`: resolve it in `$WS/wt/plan` and commit.

Then relaunch with the same call plus, from the ledger, `done: [complete task numbers]`, `reviewed: [reviewed track names]`, `merged: true` once the merge is on the branch, `answers: {"<task number or track name>": "<answer>"}`, and `resumeFromRunId` when the run id is from this session.

## 4. Final review
- `approved`: continue.
- `fixed`: read `git diff <fix.base>..<fix.head>` and confirm every finding is addressed and `fix.tests` shows the suite passing. Fix anything left yourself, then run the suite once.
- `needs_fixes`: decide each finding as you would a halt.

When `GHOSTTWRITER_SURFACE` is set and the review stands approved: `gtw goal done <n>` for each of the plan's goals.

## 5. Done gate
Set the NOW row's stage to `review`. Present the status table (task, track, model, status, commits) and any finding still open.
Gate: "Ship: merge, PR, or not yet?" Default: PR when `git remote` prints anything, else merge.
On merge or PR, invoke `maktub:ship` with the plan path and the choice. On not yet, say what remains and stop.
`````

Replace `skills/ship/SKILL.md` with:
`````markdown
---
name: ship
description: Stage 3 of 3. Use when an executed branch passed its review and the user chose merge or PR: bring PROJECT.html, NOW.md and BACKLOG.md up to date, delete the plan, merge or open the PR, clean up.
---

# Stage 3 of 3: ship

Open every run with the line `Stage 3 of 3: ship`. Inputs: the plan path and the choice, merge or PR. Set `P=${CLAUDE_PLUGIN_ROOT}`.
Work in `$WS/wt/plan` on the plan branch, where `WS=$($P/scripts/workspace <plan>)`.
The user already chose at the done gate, so nothing here asks them anything.

## 1. Docs
- `docs/PROJECT.html` (created from `$P/templates/project.html` when missing): replace the inner HTML of `#architecture`, `#components` and `#talk` from the plan's `## Design` section: the figure with its caption as Figure 1, the components table, and one paragraph on how the parts call each other. Replace, never append. Touch `#purpose` only when the plan changed what the project is.
- Lasting constraints: the plan's Constraints that describe the system rather than the build go to CLAUDE.md under a heading named for the subsystem, one line each. Skip what CLAUDE.md already says.
- `docs/BACKLOG.md` (created from `$P/templates/BACKLOG.md` when missing): one line per finding left open and per follow-up in the ledger: `- <today> · <what> · why: <why> · from: <plan slug>`.
- `docs/NOW.md`: remove this plan's row; add a line under Waiting to deploy when the change needs a deploy step; keep Next to five lines.

## 2. Commit
`git rm <plan>`, then one commit on the plan branch: `Ship <plan title>: docs current, plan removed`. The deletion and the doc updates are in the same commit.

## 3. Merge or PR
Merge:
1. `git -C <repo> switch <default branch> && git merge --no-ff <branch> -m "Merge <branch>"`
2. `git worktree remove` for `$WS/wt/plan` and each `$WS/wt/<track>`, then `git worktree prune`.
3. `git branch -d <branch>` and each `<branch>--<track>`, then `rm -rf $WS`.

PR:
1. `git push -u origin <branch>`
2. `gh pr create --title "<plan title>" --body "<what shipped, in five lines, plus the status table>"`
3. Worktrees and `$WS` are removed after the PR merges, with merge steps 2 and 3.

## 4. Close
When `GHOSTTWRITER_SURFACE` is set: `gtw note ""`, then `gtw status done`.
Say "Shipped. NOW.md has <n> active items; BACKLOG.md has <m>." Nothing else.
`````

In `skills/debug/SKILL.md` replace the line `6. Run the test, then the whole suite.` with:
```text
6. Run the test, then the tests of every file you touched. The full suite waits for the merge.
```

Replace `contracts/implementer.md` with:
`````markdown
# Implementer contract

## Role
Carry out one brief, or one list of review findings, in the worktree named in the dispatch, on the branch checked out there.
You never dispatch subagents.
You never switch branches or touch other worktrees.
The brief was written to leave you no decisions. Take every name, signature, path, value and message from it verbatim.

## A brief
1. Run `git rev-parse HEAD` and keep the result as `base`.
2. Read the brief named in the dispatch. It ends with the plan's constraints.
3. Write the tests first, from the brief's test cases. Run the brief's `**Test:**` command and see them fail.
4. Implement. When the brief gives code, use it as written. When it cannot work against the real tree, make the smallest change that does and say so in `deviations`.
5. Run the `**Test:**` command and see it pass. Run nothing wider: never the full suite, unless the dispatch has a `Suite:` line.
6. Commit as `Task N: <the task's name>`.

## Findings
When the dispatch has a `Findings:` line instead of a brief:
1. `base` is HEAD before your first change.
2. Fix each finding, or say in `deviations` why not.
3. Run the tests of the files you changed. When the dispatch has a `Suite:` line, run that command once after your fixes and put its result in `tests`.
4. Commit as `Fix: <what>`.

## Status
- `DONE`: the work is committed and the tests you ran pass.
- `BLOCKED`: the brief cannot be carried out as written (it contradicts the tree, or a dependency is missing). Set `question`.
- `NEEDS_CONTEXT`: a decision the brief does not make. Set `question`.

On `BLOCKED` or `NEEDS_CONTEXT`: stop, commit nothing further, return.

## Return
Return the JSON block below and nothing else. `deviations` lists every place you departed from the brief and anything the reviewer should know; write no report file.

```json
{"status": "DONE|BLOCKED|NEEDS_CONTEXT", "base": "sha", "head": "sha", "commits": ["sha"],
 "tests": "command and result", "deviations": [], "question": null}
```
`````

Replace `contracts/reviewer.md` with:
`````markdown
# Reviewer contract

## Role
Review the commit range named in the dispatch against what was asked for.
You never dispatch subagents.
You never edit files. You may run commands.

## Read
1. The review package: run the command on the dispatch's `Range:` line and read the whole file it prints.
2. In a track review: the briefs on the `Briefs:` line, and the plan named in the dispatch's first line where a brief looks wrong.
3. In a branch review: the whole plan.

## Check
1. Does the change do what the briefs, or the plan, require: every interface, value, message and test case?
2. Is it correct code you would merge?

Trust nothing you were told; check it against the diff.
A track review runs each brief's `**Test:**` command once, and nothing wider.
A branch review also checks every Review focus line and every item on the `Fixed after track reviews` line.
When the dispatch has a `Suite:` line, run that command once and set `suite` to `pass` or `fail`; a failure is a `critical` finding with the failing output in `what`. Without that line, `suite` is `not run`.

## Findings
- `critical`: wrong behaviour, data loss, a security hole, does not build, tests fail.
- `important`: a bug, a missing requirement, a missing or wrong test.

Report nothing smaller: no naming, style or comment remarks, and no praise.
`fix` says concretely what to change.
`plan_conflict` is true when the brief itself contradicts the plan's Design, Interfaces or Constraints. Say which lines in `what`.

## Return
Return the JSON block below and nothing else. An empty `findings` approves the range.

```json
{"findings": [{"severity": "critical|important", "file": "", "line": 0, "what": "", "fix": "", "plan_conflict": false}],
 "suite": "pass|fail|not run"}
```
`````

Replace `contracts/integrator.md` with:
`````markdown
# Integrator contract

## Role
Merge the track branches named in the dispatch into the plan branch, in the order given, in the worktree given.
You never dispatch subagents.
You run no tests; the branch review runs the suite.

## Steps
1. For each branch, in order: `git merge --no-ff <branch>`.
2. On a conflict: resolve it keeping both sides' intent, record the `file` and one line of `resolution`, commit.
3. When a conflict cannot be resolved with confidence: `git merge --abort`, leave the tree clean, and return `conflict`.

## Return
Return the JSON block below and nothing else.

```json
{"status": "merged|conflict", "conflicts": [{"file": "", "resolution": ""}]}
```
`````

Delete with `git rm`: `skills/plan/SKILL.md`, `contracts/adjudicator.md`, `scripts/new-spec`, `scripts/plan-graph`, `templates/spec.html`, `tests/t-new-spec.sh`, `tests/t-plan-graph.sh`, `docs/plans/2026-10-08-maktub-v1.md`, `docs/specs/2026-10-08-maktub-design.html`.

Leave `docs/specs/2026-11-14-lean-maktub.html` and `docs/plans/2026-11-14-lean-maktub.md` in place; they are this work's own documents.

- [ ] **Step 4: Run the tests, expect pass**
Run: `tests/run`  Expected: `all test files passed`.

- [ ] **Step 5: Commit**
git commit -m "Three stages: new skills and contracts; plan skill, adjudicator, spec template and plan-graph removed"

## Task 2: Plan format with Suite, Goal, Model and Test

**Track:** foundation
**Depends on:** Task 1
**Files:**
- Modify: scripts/planlib.py
- Modify: scripts/plan-lint
- Modify: scripts/tracks
- Modify: scripts/task-brief
- Modify: templates/plan.md
- Modify: tests/fixtures/valid.md
- Modify: tests/fixtures/mixed.md
- Modify: tests/fixtures/e4.md
- Modify: tests/fixtures/e5.md
- Modify: tests/fixtures/e6.md
- Modify: tests/fixtures/e7.md
- Modify: tests/fixtures/e9.md
- Create: tests/fixtures/e11.md
- Create: tests/fixtures/e12.md
- Modify: tests/templates
- Test: tests/t-planlib.sh
- Test: tests/t-plan-lint.sh
- Test: tests/t-tracks.sh
- Test: tests/t-task-brief.sh
**Interfaces:**
- Produces: `planlib.MODELS`, `Plan.suite`, `Plan.goals`, `Task.model`, `Task.test`, `tracks PLAN [--create] [--briefs]`, `task-brief PLAN N [OUT]`
- Consumes: none

Read sections 6.1 to 6.4 of `docs/specs/2026-11-14-lean-maktub.html` first. They define the format this task implements.

- [ ] **Step 1: Write the failing tests**

Replace `tests/fixtures/valid.md` with:
`````markdown
# Fixture: implementation plan

**Branch:** fixture-valid
**Suite:** python3 -m pytest

## Goal
- Rows can be read from csv and json files.
- Rows can be written back to csv.

## Design
One parser, one reader per format, one cli.

## Constraints
1. Python 3.12 standard library only.

## Review focus
- An empty input file: parse returns an empty list rather than raising.

## Tracks
| Track | Tasks | Runs |
|---|---|---|
| foundation | 1 | first, alone |
| a | 2, 3 | in parallel |
| b | 4 | in parallel |
| integration | 5 | last, alone |

## Task 1: parser core

**Track:** foundation
**Model:** sonnet
**Depends on:** none
**Files:**
- Create: src/core.py
- Test: tests/test_core.py
**Interfaces:**
- Produces: `parse(text) -> list[Row]`, `Row` with fields `name` and `value`
- Consumes: none
**Test:** `python3 -m pytest tests/test_core.py`

`parse` returns one `Row` per non-empty line.
````text
```python
## Task 9: decoy heading inside a nested fence
def parse(text):
    return []
```
````
Test cases: an empty string returns an empty list.

## Task 2: csv reader

**Track:** a
**Model:** opus-low
**Depends on:** Task 1
**Files:**
- Create: src/csv_reader.py
- Test: tests/test_csv.py
**Interfaces:**
- Produces: `read_csv(path) -> list[Row]`
- Consumes: `parse`, `Row`
**Test:** `python3 -m pytest tests/test_csv.py`

Read the file, split lines, call parse on each.
Test cases: an empty file returns an empty list.

## Task 3: csv writer

**Track:** a
**Model:** sonnet
**Depends on:** Task 2
**Files:**
- Create: src/csv_writer.py
- Test: tests/test_csv_writer.py
**Interfaces:**
- Produces: `write_csv(rows, path) -> None`
- Consumes: `read_csv`
**Test:** `python3 -m pytest tests/test_csv_writer.py`

Write one line per row.
Test cases: writing no rows and reading them back gives an empty list.

## Task 4: json reader

**Track:** b
**Model:** opus-medium
**Depends on:** Task 1
**Files:**
- Create: src/json_reader.py
- Test: tests/test_json.py
**Interfaces:**
- Produces: `read_json(path) -> list[Row]`
- Consumes: `parse`
**Test:** `python3 -m pytest tests/test_json.py`

json.load, then parse each item.
Test cases: a file holding an empty array returns an empty list.

## Task 5: cli

**Track:** integration
**Model:** opus-low
**Depends on:** Task 3, Task 4
**Files:**
- Create: src/cli.py
- Test: tests/test_cli.py
**Interfaces:**
- Produces: `main(argv) -> int`
- Consumes: `read_csv`, `read_json`, `write_csv`
**Test:** `python3 -m pytest tests/test_cli.py`

argparse with a subcommand per reader; write_csv at the end.
Test cases: no arguments returns 2.
`````

Rebuild `e4.md`, `e5.md`, `e6.md`, `e7.md` and `e9.md` in `tests/fixtures/`, and create `e11.md` and `e12.md`, each as a copy of the new `valid.md` with the first line changed to `# Fixture e4` (and so on) and exactly these changes:
1. e4: Task 2's `- Create: src/csv_reader.py` and Task 4's `- Create: src/json_reader.py` both become `- Create: src/shared.py`.
2. e5: Task 4's `**Depends on:** Task 1` becomes `**Depends on:** Task 2`.
3. e6: Task 2's Consumes line becomes ``- Consumes: `parse`, `missing_fn` ``.
4. e7: Task 2's body line and Task 4's body line become the first and second line of this block:
```text
Read the file; add appropriate error handling. Details TBD.
Same as the csv reader, similar to Task 2.
```
5. e9: the `**Suite:**` line is removed.
6. e11: Task 2's `**Model:** opus-low` becomes `**Model:** haiku`.
7. e12: three bullets are added to `## Goal`: `- Third.`, `- Fourth.`, `- Fifth.`

In `tests/fixtures/mixed.md` delete the `**Spec:**` line and the two graph marker lines. Delete `tests/fixtures/spec-approved.html` and `tests/fixtures/spec-draft.html` with `git rm`. Leave `many.md` as it is.

In `tests/t-planlib.sh`:
1. Replace the `print('spec', ...)` line with `print('suite', p.suite, 'branch', p.branch, 'goals', p.goals)`.
2. Replace the `print('t1', ...)` line with `print('t1', t1.track, t1.model, t1.test, t1.depends, t1.files, t1.produces, t1.consumes, sorted(t1.present))`.
3. Replace the `print('crlf', ...)` line with `print('crlf', len(c.tasks), c.tasks[0].track, c.tasks[0].model, c.tasks[0].depends, c.branch, c.suite)`.
4. Add before the `print('kind', ...)` line:
```python
fenced = f'{tmp}/fenced.md'
open(fenced, 'w').write(open(f'{fix}/valid.md').read().replace('## Design', '```text\n- not a goal\n```\n\n## Design'))
print('fenced', pl.parse(fenced).goals)
print('models', pl.MODELS, 'fields', pl.FIELDS)
```
5. Replace the three matching assertions and add two:
```bash
assert_contains "$out" "suite python3 -m pytest branch fixture-valid goals ['Rows can be read from csv and json files.', 'Rows can be written back to csv.']" "header fields and goals"
assert_contains "$out" "t1 foundation sonnet python3 -m pytest tests/test_core.py [] ['src/core.py', 'tests/test_core.py'] ['parse(text) -> list[Row]', 'Row', 'name', 'value'] [] ['Depends on', 'Files', 'Interfaces', 'Model', 'Test', 'Track']" "task 1 fields"
assert_contains "$out" "crlf 5 foundation sonnet [] fixture-valid python3 -m pytest" "CRLF plan parses the same"
assert_contains "$out" "fenced ['Rows can be read from csv and json files.', 'Rows can be written back to csv.']" "a bullet inside a fence is not a goal"
assert_contains "$out" "models ('sonnet', 'opus-low', 'opus-medium') fields ('Track', 'Model', 'Depends on', 'Files', 'Interfaces', 'Test')" "constants"
```

In `tests/t-plan-lint.sh`:
1. Replace the e9 assertion line with `assert_contains "$out" "E9 plan: no **Suite:** line" "E9 no suite"`.
2. Add after the e9 lines:
```bash
out=$(lint "$FIX/e11.md"); assert_eq 1 $? "e11 exits 1"
assert_contains "$out" "E11 task 2: model haiku is not one of sonnet, opus-low, opus-medium" "E11"
out=$(lint "$FIX/e12.md"); assert_eq 1 $? "e12 exits 1"
assert_contains "$out" "E12 plan: ## Goal has 5 bullets, expected 1 to 4" "E12 too many"
```
3. Add to the mixed assertions:
```bash
assert_contains "$out" "E8 task 3: missing Model" "E8 model"
assert_contains "$out" "E8 task 3: missing Test" "E8 test"
assert_contains "$out" "E9 plan: no **Suite:** line" "E9 in mixed"
assert_contains "$out" "E12 plan: ## Goal has 0 bullets, expected 1 to 4" "E12 none"
```
4. Replace the seven lines from `r=$(make_repo)` to the `"E9 missing file"` assertion with:
```bash
{ echo '**Spec:** gone.html'; cat "$FIX/valid.md"; } > "$TMP/spec.md"
out=$(lint "$TMP/spec.md"); assert_eq 0 $? "a leftover Spec line is ignored"
assert_eq "" "$out" "a leftover Spec line prints nothing"
```

In `tests/t-tracks.sh`:
1. In the `summary` Python, print `[x["n"] for x in t["tasks"]]` in place of `t["tasks"]`. The four row assertions stay as they are.
2. Add after the `integration row` assertion:
```bash
top=$(printf '%s' "$out" | python3 -c '
import json, sys
d = json.load(sys.stdin)
print(d["branch"], "|", d["suite"], "|", d["goals"])
print(d["tracks"][1]["tasks"])')
assert_contains "$top" "fixture-valid | python3 -m pytest | ['Rows can be read from csv and json files.', 'Rows can be written back to csv.']" "branch, suite and goals"
assert_contains "$top" "[{'n': 2, 'model': 'opus-low', 'brief': '$r/.maktub/valid/task-2-brief.md'}, {'n': 3, 'model': 'sonnet', 'brief': '$r/.maktub/valid/task-3-brief.md'}]" "tasks carry model and brief path"
[ ! -e "$r/.maktub/valid/task-2-brief.md" ]; assert_eq 0 $? "no briefs without --briefs"
briefed=$(python3 "$ROOT/scripts/tracks" "$r/valid.md" --briefs); assert_eq "$out" "$briefed" "--briefs prints the same JSON"
for n in 1 2 3 4 5; do [ -s "$r/.maktub/valid/task-$n-brief.md" ]; assert_eq 0 $? "brief $n written"; done
```

In `tests/t-task-brief.sh`:
1. Replace the `"ends with task 1's last line"` assertion with:
```bash
assert_contains "$brief" "Test cases: an empty string returns an empty list." "holds the task body"
assert_contains "$brief" $'empty list.\n\n## Constraints\n1. Python 3.12 standard library only.' "constraints follow one blank line"
assert_eq "1. Python 3.12 standard library only." "$(tail -1 "$out")" "ends with the plan's constraints"
assert_not_contains "$brief" "## Review focus" "constraints stop at the next heading"
```
2. After the `"task 1 of many"` assertion add:
```bash
assert_eq "Body of task 1 only." "$(tail -1 "$out")" "no Constraints section: the brief ends with the task"
```
3. Replace the `"last task runs to end of file"` assertion with:
```bash
assert_contains "$(cat "$TMP/five.md")" "Test cases: no arguments returns 2." "last task runs to end of file"
```

In `tests/templates` replace the line that greps `graph:start` with:
```bash
for w in '**Suite:**' '**Model:**' '**Test:**' '## Goal' '## Design'; do grep -qF -- "$w" templates/plan.md 2>/dev/null || { echo "templates/plan.md: no $w"; fail=1; }; done
if grep -q 'graph:start' templates/plan.md 2>/dev/null; then echo "templates/plan.md: graph markers remain"; fail=1; fi
```

- [ ] **Step 2: Run them, expect failure**
Run: `tests/t-planlib.sh; tests/t-plan-lint.sh; tests/t-tracks.sh; tests/t-task-brief.sh; tests/templates`  Expected: `t-planlib.sh` fails with `AttributeError: 'Plan' object has no attribute 'suite'`; the others report failed assertions.

- [ ] **Step 3: Implement**

`scripts/planlib.py`:
1. `FIELDS = ('Track', 'Model', 'Depends on', 'Files', 'Interfaces', 'Test')` and `MODELS = ('sonnet', 'opus-low', 'opus-medium')`. The `FIELD` regex accepts the six names.
2. `Plan` gains `suite: str = None` and `goals: list` (default empty) and loses `spec` and `has_graph`. `Task` gains `model: str = None` and `test: str = None`.
3. `suite` is the rest of the first line matching `^\*\*Suite:\*\*\s*(.+)$`, stripped of surrounding whitespace and backticks.
4. `goals` is the text after `- ` of every line that starts with `- ` inside the `## Goal` section of `plan.prose` (the fence-stripped text), in order, stripped. The section ends at the next line that starts with `## `.
5. A `**Model:**` line sets `task.model` to the rest of the line, or None when empty. A `**Test:**` line sets `task.test` to the rest of the line with surrounding backticks removed, or None when empty.
6. The module docstring becomes `"""Parse a Maktub plan. Standard library only."""`.

`scripts/plan-lint`:
1. Remove `spec_status` and the whole E9 spec block.
2. Add `E9 plan: no **Suite:** line` when `p.suite` is empty.
3. Add `E11 task N: model X is not one of sonnet, opus-low, opus-medium` when a task has a model that is not in `planlib.MODELS`. A task with no Model line gets only its E8.
4. Add `E12 plan: ## Goal has K bullets, expected 1 to 4` when the number of goals is outside 1 to 4.
5. The docstring becomes `"""Check a plan. One finding per line, exit 1 if any."""`.

`scripts/tracks`: print the object of spec section 6.3. Top level keys in this order: `branch`, `suite`, `goals`, `tracks`. Each task is `{"n": N, "model": <the task's model>, "brief": "<workspace>/task-N-brief.md"}` in that key order. With `--briefs`, run `scripts/task-brief PLAN N` for every task before printing; when one fails, print its stderr to stderr and exit 1. The usage line becomes `usage: tracks PLAN [--create] [--briefs]`. `--create` behaves as before.

`scripts/task-brief`: after the task's text, when the plan has a `## Constraints` heading outside any fence, append one empty line and then that section from its heading up to, not including, the next line that starts with `## ` outside a fence, with trailing empty lines dropped. When there is no such section, the output is the task alone, as today. Update the comment on line 2 to say the brief ends with the plan's constraints.

Replace `templates/plan.md` with:
`````markdown
# <Title>

**Branch:** <slug>
**Suite:** <the project's full test command>

## Goal
- <an outcome the user can check; one to four bullets>

## Design
<a Mermaid figure with real names and a numbered caption>

| Component | Responsibility | Depends on |
|---|---|---|

<how the parts call each other>

## Interfaces
<exact names, signatures, file formats, messages>

## Constraints
1. <one-line rule with exact values>

## Review focus
<at most five lines: an input or condition no test exercises, and the behaviour a reasonable person expects>

## Out of scope

## Tracks
| Track | Tasks | Runs |
|---|---|---|
| foundation | 1, 2 | first, alone |
| <name> | 3, 4 | in parallel |
| <name> | 5 | in parallel |
| integration | 6 | last, alone |

## Task N: <name>

**Track:** <name>
**Model:** sonnet | opus-low | opus-medium
**Depends on:** none | Task a, Task b
**Files:**
- Create: exact/path
- Modify: exact/path
- Test: exact/path
**Interfaces:**
- Produces: `name(signature)`
- Consumes: `name` from an earlier task, or none
**Test:** `<a command that runs only this task's tests>`

<What to build: every name, path, value and message exact.>
<Test cases, one line each: the input and the expected result.>
<Code only where the algorithm is the point.>
`````

- [ ] **Step 4: Run the tests, expect pass**
Run: `tests/run`  Expected: `all test files passed`.

- [ ] **Step 5: Commit**
git commit -m "Plan format: Suite, Goal, Model and Test; tracks prints models and brief paths; briefs carry the constraints"

## Task 3: The thin engine

**Track:** engine
**Depends on:** none
**Files:**
- Modify: workflows/engine.js
- Test: tests/engine
**Interfaces:**
- Produces: `engine.js` taking the args and returning the value of spec section 6.5
- Consumes: none

Read sections 4, 6.5 and 6.6 of `docs/specs/2026-11-14-lean-maktub.html` first. Section 6.5 gives the arguments, the model table, every dispatch prompt line for line, and the return value. This task rewrites `workflows/engine.js` and `tests/engine` to match it. Rules that complete section 6.5:

1. `meta` stays a literal export with `name: 'engine'` and the phases `Foundation`, `Tracks`, `Merge`, `Review`.
2. Every agent call passes a JSON schema for its contract's return block (section 6.6), a `label` from the model table, its `phase`, the `model` and `effort` from the model table, and `agentType` when `args.agentType` is not null. `effort` is left out where the table says not set.
3. A track is reviewed when its kind is `parallel`, or when its kind is `foundation` and `args.tracks` has more than one track. An `integration` track is never reviewed.
4. Order: foundation tracks; then, when there are parallel tracks and nothing has halted, the setup agent (prompt: `In <worktree> run: <pluginRoot>/scripts/tracks <plan> --create` and `Return its output.`), then the parallel tracks through a pool of `args.maxTracks || 2` workers; then the integrator; then integration tracks; then the branch review. The setup agent and the integrator are skipped when `args.merged` is true.
5. A track runs its tasks in order, then its review. A task in `args.done` gets status `done before this run` and no agent. A track in `args.reviewed` gets no review.
6. An implementer that returns nothing, `BLOCKED` or `NEEDS_CONTEXT` halts its track: `{track, task: N, question}`, where the question is the implementer's, or `the implementer returned nothing`. The track's later tasks get status `skipped: track halted`.
7. A reviewer that returns nothing halts the track with task `"review"`. A finding with `plan_conflict` true does the same, with the conflicting findings as the question, unless `args.answers` has an entry for the track name.
8. Findings lead to exactly one fixer and no second review. A fixer that returns anything but `DONE` halts the track with task `"fix"`. A reviewed track adds `{track, findings, fixed}` to `reviews`, where `findings` are the finding texts and `fixed` the fixer's commits.
9. A finding's text is `<severity> <file>:<line> <what>. Fix: <fix>`.
10. A setup agent that returns nothing halts with track and task `"setup"` and the question `the setup agent returned nothing; run scripts/tracks --create by hand and relaunch`.
11. After any halt, tracks already in the pool finish, and the run returns with `merge` and `review` null.
12. An integrator that returns nothing or `conflict` sets `merge.status` to `conflict` with each conflict as `<file>: <resolution>` (or `the integrator returned nothing`), and the run returns with `review` null. With `args.merged` true, `merge` is `{status: 'merged', conflicts: []}`. With no parallel tracks, `merge` is null and the run continues.
13. A branch reviewer that returns nothing gives `review` `{status: 'needs_fixes', findings: ['the branch reviewer returned nothing'], suite: 'fail', fix: null}`. No findings gives `approved` with `fix` null. Findings lead to one branch fixer: `DONE` gives `fixed` with `fix: {base, head, commits, tests}`; anything else gives `needs_fixes` with `fix` null.
14. `tasks` is sorted by task number. The script calls no clock and no random source.
15. The file is at most 80 lines and 7,000 bytes.

- [ ] **Step 1: Write the failing tests**
Rewrite `tests/engine`, keeping its scaffold (`run`, the fake `agent`, label-prefix matching, the `ok` counter, the final `engine: N passed, M failed` line and exit code). The default arguments are a plan of five tasks in four tracks: `foundation` [1, model `sonnet`], `a` [2 `opus-low`, 3 `opus-medium`], `b` [4 `sonnet`], `integration` [5 `opus-low`], with `agentType: 'proj-dev'`, `suite: 'tests/run'`, `base: 'base0'`, `branch: 'b'`, `worktree: '/r'`, `pluginRoot: '/pl'`, `plan: '/r/docs/plans/p.md'`, track branches `b--a` and `b--b`, track worktrees `/ws/wt/a` and `/ws/wt/b`, and briefs `/ws/task-N-brief.md`. Test cases:
1. Source checks: no `Date.now`, `Math.random` or `new Date()`; `meta` is a literal export; at most 80 lines and 7,000 bytes.
2. Happy path: every task `complete`; `halted` empty; `merge.status` `merged`; `review.status` `approved`; labels in the order `implement 1`, `review foundation`, `create track worktrees`, then the two tracks, then `integrate`, `implement 5`, `branch review`; no `review integration` label.
3. Models: `implement 1` has model `sonnet` and no effort; `implement 2` has `opus` and `low`; `implement 3` has `opus` and `medium`; `review a`, `integrate` have `opus` and `medium`; `create track worktrees` has `sonnet` and `low`; `branch review` has `fable` and no effort; every call has `agentType` `proj-dev`. With `agentType: null`, no call has an `agentType` key.
4. Prompts: `implement 2` is exactly the five lines of section 6.5 with `Worktree: /ws/wt/a` (no answer line); `review a` contains `Briefs: /ws/task-2-brief.md, /ws/task-3-brief.md` and `/pl/scripts/review-package /r/docs/plans/p.md $(git merge-base b HEAD) HEAD`; `review foundation` contains `/pl/scripts/review-package /r/docs/plans/p.md base0 HEAD`; only the `branch review` and `branch fix` prompts contain `Suite:`; no prompt has more than 8 lines.
5. Parallel cap: with three parallel tracks and implementers that record how many are in flight, the maximum is 2; with `maxTracks: 3` it is 3.
6. Single track: with only the foundation track, the labels are `implement 1` and `branch review`, and `merge` is null.
7. Findings: `review a` returning one finding leads to exactly one `fix a` (model `opus`, effort `medium`) whose prompt has the line `Findings: important x.py:3 off by one. Fix: use <`, no second `review a`, and `reviews` holds `{track: 'a', findings: [that text], fixed: [the fixer's commits]}`. The `branch review` prompt then has that text on its `Fixed after track reviews, confirm each:` line.
8. plan_conflict: the same finding with `plan_conflict: true` gives no `fix a`, one halt `{track: 'a', task: 'review'}` whose question contains `off by one`, task 4 `complete`, and `merge` and `review` null. With `answers: {a: 'keep the brief'}`, `fix a` runs and its prompt has `Answer to your earlier question: keep the brief`.
9. BLOCKED: `implement 2` returning `BLOCKED` with the question `which schema?` gives the halt `{track: 'a', task: 2, question: 'which schema?'}`, task 3 `skipped: track halted`, task 4 `complete`, and no `integrate`, `implement 5` or `branch review`.
10. Relaunch: with `done: [1, 2, 3, 4, 5]`, `reviewed: ['foundation', 'a', 'b']` and `merged: true`, the only label is `branch review` and every task is `done before this run`. With `done: [1]`, `reviewed: ['foundation']` and `answers: {2: 'use v2'}`, `implement 1` and `review foundation` are not called and `implement 2` has the line `Answer to your earlier question: use v2`.
11. Merge conflict: `integrate` returning `{status: 'conflict', conflicts: [{file: 'x.py', resolution: 'could not'}]}` gives `merge` `{status: 'conflict', conflicts: ['x.py: could not']}`, `review` null and no `implement 5`.
12. Branch findings: `branch review` returning one finding and `suite: 'fail'` leads to one `branch fix` (model `opus`, effort `medium`) and `review.status` `fixed` with `fix.commits` set and `review.suite` `fail`; with the fixer returning `BLOCKED`, `review.status` is `needs_fixes`.
13. Lost agents: a setup agent returning nothing halts with task `setup`; a branch reviewer returning nothing gives `needs_fixes`.

- [ ] **Step 2: Run them, expect failure**
Run: `tests/engine`  Expected: failures, the first of them on the line and byte limits and on the label `review foundation`.

- [ ] **Step 3: Implement**
Rewrite `workflows/engine.js` to the rules above and section 6.5. Keep the present file's dense style: one schema helper, one `opts` helper that builds label, phase, schema, model, effort and agentType, and `lines(...)` to join prompt lines and drop absent ones.

- [ ] **Step 4: Run the tests, expect pass**
Run: `tests/engine`, then `tests/run`  Expected: `engine: N passed, 0 failed`, then `all test files passed`.

- [ ] **Step 5: Commit**
git commit -m "Thin engine: models per task, one review per track, one fix, suite only in the branch review"

## Task 4: show opens pages in the Ghosttwriter side pane

**Track:** show
**Depends on:** none
**Files:**
- Modify: scripts/show
- Test: tests/t-show.sh
**Interfaces:**
- Produces: `scripts/show FILE` with the Ghosttwriter branch of spec section 6.7
- Consumes: none

- [ ] **Step 1: Write the failing tests**
In `tests/t-show.sh`, inside `pick`, add `GHOSTTWRITER_SURFACE=` to the environment assignments on the line that sets `PATH="$fake:$PATH"`, so the existing cases never reach a real `gtw`.

Add before `report`:
```bash
# Ghosttwriter: a fake gtw logs its arguments; GTW_EXIT sets its exit code.
cat > "$fake/gtw" <<'FAKE'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$GTW_LOG"; exit "${GTW_EXIT:-0}"
FAKE
chmod +x "$fake/gtw"
gshow() { # gtw-exit-code surface file; prints show's stdout
  : > "$TMP/gtw.log"; : > "$TMP/tb.log"; printf '{"browsers":[]}' > "$TMP/ls.json"
  PATH="$fake:$PATH" GTW_LOG="$TMP/gtw.log" GTW_EXIT="$1" GHOSTTWRITER_SURFACE="$2" FAKE_LS="$TMP/ls.json" TB_LOG="$TMP/tb.log" MAKTUB_NO_OPEN= MAKTUB_CALLER_TTY=/dev/ttys006 \
    bash "$ROOT/scripts/show" "$3"
}
rm -rf "$r/.maktub/view"
out=$(gshow 0 S1 "$r/docs/plan.md")
assert_eq "$r/docs/plan.md" "$out" "ghosttwriter: prints the markdown file's own path"
assert_eq "show $r/docs/plan.md --pane" "$(cat "$TMP/gtw.log")" "ghosttwriter: gtw show FILE --pane"
[ ! -e "$r/.maktub/view/plan.html" ]; assert_eq 0 $? "ghosttwriter: markdown is not rendered"
assert_eq "" "$(cat "$TMP/tb.log")" "ghosttwriter: terminal-browser is not called"
out=$(cd "$r" && gshow 0 S1 docs/plan.md); assert_eq "$r/docs/plan.md" "$out" "ghosttwriter: a relative path is made absolute"
out=$(gshow 3 S1 "$r/docs/plan.md")
assert_eq "$r/.maktub/view/plan.html" "$out" "gtw fails: falls back to the rendered page"
assert_eq "new-tab $r/.maktub/view/plan.html" "$(head -1 "$TMP/tb.log")" "gtw fails: terminal-browser opens it"
out=$(gshow 0 "" "$r/page.html")
assert_eq "" "$(cat "$TMP/gtw.log")" "no surface: gtw is not called"
out=$(GHOSTTWRITER_SURFACE=S1 PATH="$fake:$PATH" GTW_LOG="$TMP/gtw.log" bash "$ROOT/scripts/show" "$r/page.html")
assert_eq "" "$(cat "$TMP/gtw.log")" "MAKTUB_NO_OPEN: gtw is not called"
```

- [ ] **Step 2: Run it, expect failure**
Run: `tests/t-show.sh`  Expected: `FAIL ghosttwriter: prints the markdown file's own path` and `FAIL ghosttwriter: gtw show FILE --pane`.

- [ ] **Step 3: Implement**
In `scripts/show`, directly after the line `[ -f "$f" ] || { echo "no such file: $f" >&2; exit 2; }`, add:
```bash
if [ -n "${GHOSTTWRITER_SURFACE:-}" ] && [ -z "${MAKTUB_NO_OPEN:-}" ] && command -v gtw >/dev/null; then
  src="$(cd "$(dirname "$f")" && pwd -P)/$(basename "$f")"
  if gtw show "$src" --pane >/dev/null 2>&1; then printf '%s\n' "$src"; exit 0; fi
fi
```
Change the comment on line 2 to:
```bash
# Show a page beside the conversation: in Ghosttwriter's side pane, else HTML as is and markdown rendered first.
```

- [ ] **Step 4: Run the tests, expect pass**
Run: `tests/t-show.sh`, then `tests/run`  Expected: `t-show.sh: N passed, 0 failed`, then `all test files passed`.

- [ ] **Step 5: Commit**
git commit -m "show: open pages in the Ghosttwriter side pane when there is one"

## Task 5: Final budgets, README and plugin description

**Track:** integration
**Depends on:** Task 1, Task 3
**Files:**
- Modify: tests/budget
- Modify: README.md
- Modify: .claude-plugin/plugin.json
- Test: tests/t-integration.sh
**Interfaces:**
- Produces: none
- Consumes: `tests/budget`

- [ ] **Step 1: Write the failing tests**
In `tests/budget`:
1. Change `check workflows/engine.js 120` to `check workflows/engine.js 80`.
2. Add after it `check templates/plan.md 60`.
3. Add after the `bytes "skills and contracts"` line:
```bash
bytes "engine.js" 7000 workflows/engine.js
bytes "everything shipped" 50000 skills/*/SKILL.md contracts/*.md workflows/engine.js $(find scripts templates -maxdepth 1 -type f)
```

In `tests/t-integration.sh` add before `report`:
```bash
for w in "maktub:execute" "Stage 3" "gtw" "one plan document" "Ship: merge, PR, or not yet?"; do assert_contains "$r" "$w" "README mentions $w"; done
for w in "maktub:plan" "Engine A" "Engine B" "adjudicator" "docs/specs" "376"; do assert_not_contains "$r" "$w" "README no longer mentions $w"; done
assert_contains "$r" "it classifies the work, writes the plan and leads to maktub:execute and maktub:ship." "README has the new CLAUDE.md paragraph"
assert_not_contains "$(cat .claude-plugin/plugin.json)" "HTML spec" "plugin description is current"
```

- [ ] **Step 2: Run them, expect failure**
Run: `tests/budget; tests/t-integration.sh`  Expected: `tests/budget` passes when Tasks 1 to 4 met their limits; `t-integration.sh` fails on the README and plugin assertions.

- [ ] **Step 3: Implement**
Rewrite `README.md` for the three-stage workflow. Keep the section order and the Install section as they are, and change the rest to match sections 3, 4 and 6.7 to 6.10 of `docs/specs/2026-11-14-lean-maktub.html`:
1. Opening paragraph: the session is the architect and writes one plan document; cheaper models implement it on parallel tracks; each track is reviewed once and the merged branch once; shipped work leaves no stale documents.
2. "The three stages": `maktub:brainstorm` (Stage 1), `maktub:execute` (Stage 2), `maktub:ship` (Stage 3), one bullet each, then the `maktub:debug` line.
3. "Gates": the table of spec section 6.9, with the gate sentences word for word.
4. "How the pieces fit": the Mermaid flowchart of spec Figure 1 and its caption.
5. The paragraph to paste into `~/.claude/CLAUDE.md` is exactly:
```
Development workflow: Maktub. When I want to build or change something, use maktub:brainstorm;
it classifies the work, writes the plan and leads to maktub:execute and maktub:ship. For bugs use
maktub:debug. docs/NOW.md in a project says what is in flight; read it before starting work there.
```
6. "Pages beside the conversation": `scripts/show FILE` opens the file in the Ghosttwriter side pane with `gtw show FILE --pane` when `GHOSTTWRITER_SURFACE` is set; otherwise it behaves as the present text describes. Add one sentence on goals: the plan's Goal bullets become the session's Ghosttwriter goals and are checked when the branch review passes.
7. "Cost": no token count; say there are four skill descriptions, no hooks, no agents and no MCP servers, that agents read contracts and briefs from files, and that task agents run only their task's tests while the full suite runs once in the branch review.
8. "Tests": unchanged apart from dropping any mention of removed test files.

In `.claude-plugin/plugin.json` set `description` to:
```
Design-to-ship workflow: the session writes one plan document as architect, cheaper models implement it on parallel tracks, each track and the merged branch are reviewed once, and shipping leaves the docs current.
```

- [ ] **Step 4: Run the tests, expect pass**
Run: `tests/run`  Expected: `all test files passed`.

- [ ] **Step 5: Commit**
git commit -m "Final budgets, README and plugin description for the three-stage workflow"
