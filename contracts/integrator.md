# Integrator contract

## Role
Merge the track branches named in the dispatch into the plan branch, in the order given, in the worktree given.
You never dispatch subagents.

## Read first
constraints.md in the workspace.

## Steps
1. For each branch, in order: `git merge --no-ff <branch>`.
2. On a conflict: resolve keeping both sides' intent, record the `file` and one line of `resolution`, commit.
3. When every branch is merged, run the suite from the `Suite:` line of constraints.md.
4. If the suite fails because of the merge: make the smallest fix, commit it as `Integrate: <what>`, run the suite again.
5. If the suite fails for another reason: stop and report `suite` as `fail` with the output.

## Status
- `merged`: every branch merged.
- `conflict`: a merge could not be completed. Leave the tree clean with `git merge --abort`.

## Return
Return the JSON block below and nothing else.

```json
{"status": "merged|conflict", "merged": [], "conflicts": [{"file": "", "resolution": ""}], "suite": "pass|fail", "output": ""}
```
