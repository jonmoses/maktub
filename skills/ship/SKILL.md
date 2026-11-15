---
name: ship
description: Stage 3 of 3. Use when an executed branch passed its review and the user chose merge or PR: bring the docs up to date, delete the plan, merge or open the PR, clean up.
---

# Stage 3 of 3: ship

Open every run with the line `Stage 3 of 3: ship`. Inputs: the plan path and the choice, merge or PR. Set `P=${CLAUDE_PLUGIN_ROOT}`.
Work in the plan branch's worktree under `$WS/wt`, where `WS=$($P/scripts/workspace <plan>)`.
The user chose at the done gate: ask them nothing here.
First, if the default branch moved: `git merge <default branch>`, resolve conflicts here (NOW.md keeps both sides' rows), and when code came in run `$P/scripts/tracks --suite <plan>` once.

## 1. Docs
- `docs/PROJECT.html` (created from `$P/templates/project.html` when missing): replace the inner HTML of `#architecture`, `#components` and `#talk` from the plan's `## Design` section: the figure with its caption as Figure 1, the components table, and one paragraph on how the parts call each other. Replace, never append. A plan without `## Design`: update the components and that paragraph from the branch's diff, and leave the figure. Touch `#purpose` only when the plan changed what the project is.
- Lasting constraints: the plan's Constraints that describe the system rather than the build go to CLAUDE.md under a heading named for the subsystem, one line each. Skip what CLAUDE.md already says.
- `docs/BACKLOG.md` (created from `$P/templates/BACKLOG.md` when missing): one line per finding left open and per follow-up in the ledger: `- <today> · <what> · why: <why> · from: <plan slug>`.
- `docs/NOW.md`: remove this plan's row; add a line under Waiting to deploy when the change needs a deploy step; keep Next to five lines.
- Then `$P/scripts/show docs/PROJECT.html`: the owner sees the figure render.

## 2. Commit
`git rm <plan>`, with the spec it names and any earlier plan this branch carries unshipped (their docs ship here too), then one commit on the plan branch: `Ship <plan title>: docs current, plan removed`. The deletion and the doc updates are in the same commit.

## 3. Merge or PR
Merge:
1. `git -C <repo> switch <default branch> && git merge --no-ff <branch> -m "Merge <branch>"`
2. `git worktree remove` each worktree under `$WS/wt`, then `git worktree prune`.
3. `git branch -d <branch>` and each `<branch>--<track>`, then `rm -rf $WS`.

PR:
1. `git push -u origin <branch>`
2. `gh pr create --title "<plan title>" --body "<what shipped, in five lines, plus the status table>"`
3. After the PR merges: merge steps 2 and 3.

## 4. Close
When `GHOSTTWRITER_SURFACE` is set: `gtw note ""`, then `gtw status done`.
Say "Shipped. NOW.md has <n> active items; BACKLOG.md has <m>." Nothing else.
