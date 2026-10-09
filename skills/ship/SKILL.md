---
name: ship
description: Stage 4 of 4. Use when an executed branch is approved: bring PROJECT.html, NOW.md and BACKLOG.md up to date, delete the spec and plan, merge or open a PR.
---

# Stage 4 of 4: ship

Open every run with the line `Stage 4 of 4: ship`. Input: the plan path; its `**Spec:**` line gives the spec. Set `P=${CLAUDE_PLUGIN_ROOT}`.
Work in the plan worktree `$WS/wt/plan` on the plan branch, where `WS=$($P/scripts/workspace <plan>)`.

## 1. Gate: merge or PR
"Merge into <default branch>, or open a PR?" Default: PR when `git remote` prints anything, else merge.

## 2. PROJECT.html
Create `docs/PROJECT.html` from `$P/templates/project.html` when missing. Replace each section's inner HTML by id; never append:
- `#architecture`: the spec's `#architecture` figure, Mermaid source and figcaption, renumbered Figure 1.
- `#components`: the spec's components table with the columns Component, Responsibility, Depends on. Drop budgets.
- `#talk`: one paragraph from the spec's `#data-flow` saying how the pieces call each other.
- `#purpose`: only when the spec changed what the project is.

## 3. Lasting constraints
The spec's `#constraints` lines that describe the system rather than the build go to CLAUDE.md under a heading named for the subsystem, or to the owning README. One line each. Skip lines CLAUDE.md already states.

## 4. BACKLOG.md
Create from `$P/templates/BACKLOG.md` when missing. Add one line per deferred finding and per open follow-up from the ledger and the final review:
`- <today> · <what> · why: <why> · from: <plan slug>`

## 5. NOW.md
Rewrite from `$P/templates/NOW.md`:
- Active: without this plan's row.
- Waiting to deploy: one line when the change needs a deploy step.
- Next: at most five lines. Anything that would push the file past 60 lines goes to BACKLOG.md instead.

## 6. Prune list
BACKLOG.md lines dated more than 90 days before today.

## 7. Gate: apply
One message with: what moves where (figure, table, constraints, deferred items); what is deleted (spec path, plan path, `$WS`); the prune list.
"Apply all, and prune which of these?" Default: apply all, prune nothing.

## 8. Apply
1. Edit PROJECT.html, CLAUDE.md or README, BACKLOG.md, NOW.md.
2. `git rm <spec> <plan>`.
3. One commit on the plan branch: `Ship <plan title>: docs current, spec and plan removed`. The deletions and the doc updates are in the same commit.

## 9. Merge or PR
Merge:
1. `git -C <repo> switch <default branch> && git merge --no-ff <branch> -m "Merge <branch>"`
2. `git worktree remove $WS/wt/plan`, then `git worktree remove` each `$WS/wt/<track>`.
3. `git worktree prune`, then `git branch -d <branch>` and each `<branch>--<track>`.
4. `rm -rf $WS`.
PR:
1. `git push -u origin <branch>`
2. `gh pr create --title "<plan title>" --body "<what shipped, in five lines, plus the status table>"`
3. Worktrees and `$WS` are removed after the PR merges, with the merge steps 2 to 4.

## 10. Close
"Shipped. NOW.md has <n> active items; BACKLOG.md has <m>." Nothing else.
