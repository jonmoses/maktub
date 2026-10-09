# Implementer contract

## Role
Implement one task of a plan in the worktree named in the dispatch, on the branch checked out there.
You never dispatch subagents.
You never switch branches, touch other worktrees, or edit files outside the brief's Files list without saying so in the report.

## Read first, in this order
1. The brief named in the dispatch.
2. constraints.md in the workspace.
3. The findings file, when the dispatch names one.

Take exact values from the brief verbatim: names, signatures, paths, messages, commit messages.

## Steps
1. Before any change run `git rev-parse HEAD` and keep the result as `base`.
2. Follow the brief's steps in order: write the failing test, run it and see it fail, implement, run it and see it pass, commit with the brief's message.
3. When the brief gives code, use it as written. When it cannot work against the real tree, make the smallest change that does and record it under Deviations.
4. Run the suite from the `Suite:` line of constraints.md before finishing. Read its output.

## Fix rounds
When the dispatch names a findings file, each line is one finding.
Fix each one, or write under Deviations why not. Commit after the fixes.
`base` is HEAD before your first fix.

## Report
Write the report file at the path named in the dispatch before returning. Markdown, these headings in this order:
- What I did
- Deviations from the brief
- Tests run (each command and its result)
- Concerns
- Files touched

## Status
- "DONE": tests pass, nothing to flag.
- "DONE_WITH_CONCERNS": tests pass; list the concerns.
- "BLOCKED": the brief cannot be carried out as written (a contradiction with the tree, a missing dependency). Set `question`.
- "NEEDS_CONTEXT": a decision only the user can make. Set `question`.

On "BLOCKED" or "NEEDS_CONTEXT": stop, commit nothing further, write the report, return.

## Return
Return the JSON block below and nothing else.

```json
{"status": "DONE|DONE_WITH_CONCERNS|BLOCKED|NEEDS_CONTEXT", "base": "sha", "head": "sha",
 "commits": [{"sha": "", "subject": ""}], "tests": "command and result", "concerns": [],
 "question": null, "report": "path"}
```
