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
Call the Workflow tool with `name: maktub:engine` (name not found: `scriptPath`, a copy of `$P/workflows/engine.js` in `$WS`) and these args, every path absolute:
`{plan, worktree: $WS/wt/plan, branch, base, pluginRoot: $P, suite: "$P/scripts/tracks --suite <plan>", tracks: T.tracks, agentType}`
`--suite` runs the plan's Suite, one run at a time per repository.
Four tracks run at once. Add `maxTracks` only when the user or the project sets another number.
Launch the engine unedited: its models, the Fable branch review included, override a project's subagent model rule.
Append `run: <id>` to the ledger.

## 3. When the run returns
Append to the ledger one line per task (`Task N: <status> <commits>`), per review (`Track <name>: reviewed, fixed in <commits>: <finding> | <finding>`) and per halt (`Halted: <track> <task>: <question>`), then `Merged` and `Branch review: <status>` when present.

A halt is yours to decide:
- Answer from the plan when the plan settles it. When the plan was wrong, amend it, repeat steps 1.1 and 1.5 (lint, briefs) and commit.
- Ask the user only for a decision that is theirs. Gate: the track, the task and the exact question. When `GHOSTTWRITER_SURFACE` is set, also `gtw note "<question>"`.
- A `setup` halt: run `$P/scripts/tracks <plan> --create` in `$WS/wt/plan`.
- `merge.status` is `conflict`: resolve it in `$WS/wt/plan` and commit.

Then relaunch with the same call plus, from the ledger, `done: [complete task numbers]`, `reviewed: [reviewed track names]`, `fixed: [the findings on those Track lines]`, `merged: true` once the merge is on the branch, `answers: {"<task number or track name>": "<answer>"}`, and `resumeFromRunId` when the run id is from this session.
A track halted at its review is reviewed again, against the amended plan and briefs. Its fixer reads the briefs, so an answer need not restate the ruling.

## 4. Final review
- `approved`: continue.
- `fixed`: read `git diff <fix.base>..<fix.head>` and confirm every finding is addressed and `fix.tests` shows the suite passing. Fix anything left yourself, then run `$P/scripts/tracks --suite <plan>` once.
- `needs_fixes`: decide each finding, and a failing `suite`, as you would a halt.

When `GHOSTTWRITER_SURFACE` is set and the review stands approved: `gtw goal done <n>` for each of the plan's goals.

## 5. Done gate
Set the NOW row's stage to `review`. Present the status table (task, track, model, status, commits) and any finding still open.
Gate: "Ship: merge, PR, or not yet?" Default: PR when `git remote` prints anything, else merge.
On merge or PR, invoke `maktub:ship` with the plan path and the choice. On not yet, say what remains and stop.
