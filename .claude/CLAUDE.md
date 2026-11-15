# Maktub: binding rules

## Size
- `tests/budget` holds the ceilings (skills and contracts 18,000 bytes; with scripts and templates 43,000 bytes; `workflows/engine.js` 90 lines and 8,000 bytes; a line budget per skill and contract). Never raise one: a change that needs room cuts elsewhere.
- The plugin ships no hooks, no agents and no MCP servers. No skill contains CSS.

## Workflow
- Between the owner's approval of the plan and the Workflow call, and between the ship choice and the end of ship, no skill asks the owner anything.
- No skill, contract or engine prompt tells a task agent to run the full suite. Only the branch reviewer and the branch fixer receive a `Suite:` line.
- The only agent on Fable is the branch reviewer. At most four tracks run at once unless `maxTracks` says otherwise.
- `workflows/engine.js` is the only orchestrator.

## Code
- Scripts use bash and the Python standard library only. `scripts/show` works without `gtw`.
- `master` is loaded in place by the installed plugin: work on a branch in its own worktree and run `tests/run` before merging.
