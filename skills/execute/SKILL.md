---
name: execute
description: Stage 3 of 4. Use when a linted plan exists: run it with fresh agents per task and independent reviews, on Engine B (concurrent tracks, Workflow tool) or Engine A (sequential, in this session), then hand to maktub:ship.
---

# Stage 3 of 4: execute

Open every run with the line `Stage 3 of 4: execute`. Inputs: the plan path and the engine. Set `P=${CLAUDE_PLUGIN_ROOT}`.

## Setup (both engines)
1. `$P/scripts/plan-lint <plan>` must print nothing. Otherwise stop and return to `maktub:plan`.
2. Branch and worktree:
   - `branch` is the plan's `**Branch:**` line.
   - `WS=$($P/scripts/workspace <plan>)`.
   - If `git worktree list` has no entry for `$WS/wt/plan`: `git worktree add $WS/wt/plan -b <branch>` (drop `-b` when the branch exists).
   - `base=$(git -C $WS/wt/plan rev-parse HEAD)`, recorded in the ledger the first time as `base: <sha>`.
   - From here on, the plan path is the copy inside `$WS/wt/plan`.
3. Files in the workspace:
   - `$P/scripts/task-brief <plan> N` for every task.
   - `$WS/constraints.md`: first line `Suite: <the project's full test command>` (from CLAUDE.md, package scripts or the plan's testing section; ask when unknown), then the plan's Constraints lines verbatim.
   - `$WS/progress.md` with the first line `# maktub ledger: <plan path>` when missing.
4. Tiers:
   - `agentType`: the agent in `~/.claude/agents/*.md` whose description names this repo, else null.
   - Ladder, cheapest to strongest: `haiku`, `sonnet`, `opus`, `fable`.
   - `implement`: `agent` when agentType is set, else the session's model.
   - `review`: one step below implement on the ladder; haiku stays haiku.
   - `escalate`: the top of the ladder.
5. Gate: the branch, the worktrees to create (`$P/scripts/tracks <plan>` output, one per parallel track), the three tiers, the engine, the estimated agent count.
   "Proceed, or change a tier or the engine?" Default: proceed as shown.
   On yes: rewrite the plan's NOW row with stage `executing` and the branch, commit it on the plan branch, then launch.

## Engine B
6. Call the Workflow tool with `name: maktub:engine` (the plugin registers `workflows/engine.js` under that name; when the name is not found, use `scriptPath: $P/workflows/engine.js`) and `args`, every path absolute:
   ```
   {plan, spec, worktree: $WS/wt/plan, workspace: $WS, branch, base, pluginRoot: $P,
    constraints: $WS/constraints.md,
    contracts: {implementer: $P/contracts/implementer.md, reviewer: $P/contracts/reviewer.md,
                adjudicator: $P/contracts/adjudicator.md, integrator: $P/contracts/integrator.md},
    tracks: <from scripts/tracks, each task expanded to {n, brief: $WS/task-N-brief.md, report: $WS/task-N-report.md}>,
    agentType, models: {implement, review, escalate}, fixCap: 3}
   ```
   Record the returned runId in the ledger as `run: <id>`.
7. When the run returns, append one ledger line per task from the returned table:
   - `Task N: complete (rounds r, commits ...)`
   - `Task N: minor (deferred): ...` per deferred item
   - `Task N: halted: <question>`
   If `halted` is non-empty, Gate: for each entry the track, the task and the exact question, then one line per other track with its status. Default: none; wait.
   With the answer: relaunch with the same name or scriptPath, `resumeFromRunId: <id>`, and args extended with `answers: {N: "<answer>"}` and `done: [<every task whose status is complete>]`.
   For a setup halt: run `$P/scripts/tracks <plan> --create` in `$WS/wt/plan`, then relaunch the same way.
   If `integration.status` is `conflict`: show the conflicts and ask whether to resolve by hand in `$WS/wt/plan` and relaunch, or stop.
8. Done: go to the Done gate.

## Engine A (sequential, in this session; every task runs in `$WS/wt/plan`, track worktrees are not used)
9. For each task N in order, skipping tasks the ledger marks `complete`:
   - Append `Task N: started`.
   - `BASE=$(git -C $WS/wt/plan rev-parse HEAD)`.
   - Dispatch the implementer with the Agent tool: `subagent_type: agentType`, else `general-purpose` with `model: <implement>`. The prompt is exactly:
   ```
   Implement Task N of <plan title>.
   Contract: $P/contracts/implementer.md. Read it first.
   Brief: $WS/task-N-brief.md. Your requirements; exact values verbatim.
   Report: $WS/task-N-report.md
   Worktree: $WS/wt/plan
   Constraints: $WS/constraints.md
   Earlier tasks produced: <one line per consumed interface, or "nothing you consume">
   Rulings touching your files: <ledger ruling lines, or none>
   Return only the contract's status block.
   ```
10. On `BLOCKED` or `NEEDS_CONTEXT`: append `Task N: halted: <question>`. Gate: the exact question. With the answer, re-dispatch with one more line: `Answer to your earlier question: <answer>`.
11. Review: dispatch the reviewer (`model: <review>`) with the same shape:
    - `Review Task N of <plan title>.`
    - `Contract: $P/contracts/reviewer.md. Read it first.`
    - Brief, Report, Worktree, Constraints lines as in step 9.
    - `Range: BASE..HEAD. Run $P/scripts/review-package <plan> BASE HEAD there and read the file it prints.`
    - `Findings file: $WS/task-N-review-<round>.md`
    - `Return only the contract's return block.`
12. Findings:
    - `minor`: append `Task N: minor (deferred): <severity file:line what>` to the ledger.
    - `plan_conflict` true, and every `cannot_verify` line: dispatch the adjudicator (`model: <escalate>`):
      `Adjudicate Task N of <plan title> against the spec <spec>.`, `Contract: $P/contracts/adjudicator.md. Read it first.`, Brief, Report, Constraints, `Ledger: $WS/progress.md`, `Findings: <lines>`, `Cannot verify: <lines>`, `Return only the contract's return block.`
    - A `load_bearing` ruling is a Gate: the finding, the why, the cost if wrong. Otherwise `fix` rulings stay open and `defer` rulings go to the ledger.
13. Fix loop while critical or important findings remain, at most `fixCap` = 3 rounds. Round r:
    - A fresh implementer (`model: <implement>` for rounds 1 and 2, `<escalate>` for round 3) with the step 9 prompt plus `Fix round r of 3: address every finding in $WS/task-N-review-<r-1>.md, then update the report.`
    - A re-review with the step 11 prompt, the range from the fix's base to HEAD, plus `Re-review: a verdict for every finding in $WS/task-N-review-<r-1>.md; new findings only inside the range.`
    - Findings still open after round 3 go to the adjudicator as in step 12. `fix` rulings that are not load-bearing are appended to the ledger as `Task N: unfixed at the cap: <finding>`.
14. Append `Task N: complete`. Next task.
15. After the last task, the branch review on `<escalate>`:
    - `Review the whole branch <branch> of <plan title> against the spec <spec>.`
    - `Contract: $P/contracts/reviewer.md. Read it first.`, Worktree, Constraints.
    - `Range: <base>..HEAD. Run $P/scripts/review-package <plan> <base> HEAD there and read the file it prints.`
    - `Review focus: the plan's Review focus section. Already deferred: <ledger deferred lines, or nothing>.`
    - `Findings file: $WS/branch-review-0.md`, then the return line.
    One fix pass (an implementer whose Brief line names the findings file), then one re-review with verdicts. Append `Branch review: <approved|needs_fixes>`.
16. After compaction or in a new session: read `$WS/progress.md` and continue from step 9 at the first task without `complete`.

## Done gate (both engines)
17. Rewrite the NOW row's stage to `review`. Present a status table (task, track, status, rounds, commits), the deferred findings, and the final review verdict with its open findings.
    Gate: "Ship this branch?" Default: ship.
    On yes, invoke `maktub:ship` with the plan path. On no, say what remains and stop.
