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
