# Maktub

A Claude Code plugin in which the session is the architect: it makes every design decision and writes one plan document that leaves implementers no decisions. Cheaper models implement that plan on parallel tracks, each track is reviewed once and the merged branch once, and shipped work leaves no stale documents behind.

## The three stages

- **Stage 1, `maktub:brainstorm`**: classifies the work (spike, bounded, architectural) on its own, asks only what changes the design, shows mockups for visual work and approaches when there is a real choice, then writes and lints the one plan document at `docs/plans/<date>-<slug>.md` and gets the one approval.
- **Stage 2, `maktub:execute`**: sets up the branch and worktrees and launches `workflows/engine.js` through the Workflow tool with no further prompt. Each task gets a fresh implementer on the model the plan names, each track one review and at most one fix, and the merged branch one review that runs the suite. The session decides any halt and presents the ship gate.
- **Stage 3, `maktub:ship`**: brings `docs/PROJECT.html`, `docs/NOW.md` and `docs/BACKLOG.md` up to date from the plan, deletes the plan in the same commit, then merges or opens the PR chosen at the ship gate and cleans up.

`maktub:debug` handles bugs outside the stages: reproduce, isolate, one hypothesis, fix with a failing test first.

## Gates

| Stage | Gate | What follows a yes |
|---|---|---|
| brainstorm, visual work | "Mockups are open beside this. A, B, C, or a mix?" | The picked option becomes the visual reference of the design |
| brainstorm, a real choice between designs | "Approaches are open beside this. A (recommended), B, or C?" | The plan is written |
| brainstorm, plan written | "Plan at &lt;path&gt; is open beside this: &lt;n&gt; tasks in &lt;k&gt; tracks, about &lt;a&gt; agents. Approve to start the run, or say what to change." | Goals are added and execute launches the engine with no further prompt |
| execute, halt | Only when the decision is the owner's: the track, the task and the exact question | Relaunch with the answer |
| execute, done | The status table and any open findings, then "Ship: merge, PR, or not yet?" | ship runs to the end with no further prompt |

The agent estimate at the plan gate is tasks + reviewed tracks + 4.

## How the pieces fit

```mermaid
flowchart TB
  U([Owner]) --> B[skills/brainstorm: Fable session designs and writes the plan]
  B --> P[docs/plans/date-slug.md]
  B -. pages and goals .-> G[scripts/show, gtw]
  P --> X[skills/execute]
  X --> L[scripts/plan-lint, scripts/tracks --briefs]
  X --> E[workflows/engine.js]
  E --> I[implementer per task: sonnet, opus-low or opus-medium]
  E --> R[track reviewer: opus-medium]
  E --> M[integrator: opus-medium]
  E --> BR[branch reviewer: fable, runs the suite once]
  I -. read .-> C[contracts: implementer, reviewer, integrator]
  R -. read .-> C
  I --> W[(git: plan branch, one worktree per parallel track)]
  E -- halts and the result table --> X
  X --> S[skills/ship]
```

Figure 1. The Fable session appears twice only: writing the plan, and deciding halts and the result that engine.js hands back. Everything between is on cheaper models.

## Install

The plugin is linked into the local marketplace `jonmoses-plugins` and loads in place, so edits here reach new sessions directly (`/reload-plugins` in an open one).

```sh
ln -s /Users/jonmoses/maktub /Users/jonmoses/claude-plugins/maktub
echo maktub >> /Users/jonmoses/claude-plugins/.gitignore
# add the maktub entry with "source": "./maktub" to /Users/jonmoses/claude-plugins/.claude-plugin/marketplace.json
claude plugin validate --strict /Users/jonmoses/maktub
claude plugin marketplace update jonmoses-plugins
claude plugin install maktub@jonmoses-plugins
claude plugin details maktub
```

`claude plugin validate --strict` on the marketplace directory warns that the entry is a symlink; the install dereferences it and loads the plugin. Validate the plugin directory itself.

Paste into `~/.claude/CLAUDE.md`:

```
Development workflow: Maktub. When I want to build or change something, use maktub:brainstorm;
it classifies the work, writes the plan and leads to maktub:execute and maktub:ship. For bugs use
maktub:debug. docs/NOW.md in a project says what is in flight; read it before starting work there.
```

## Pages beside the conversation

Everything the user reviews is a page, never a wall of chat. When `GHOSTTWRITER_SURFACE` is set, `scripts/show FILE` opens the file in the Ghosttwriter side pane with `gtw show FILE --pane` and prints its absolute path. Otherwise, or when `gtw` fails, it opens an HTML file, or a markdown file rendered through `templates/view.html`, in a [terminal-browser](https://github.com/zenbu-labs/terminal-browser) pane split beside the conversation, and reloads it when it is already open. Rendered markdown lands in the repo's git-ignored `.maktub/view/`. Without terminal-browser it falls back to `open`; `MAKTUB_NO_OPEN=1` only prints the path. The plan's Goal bullets become the session's Ghosttwriter goals and are checked when the branch review passes.

## Cost

Four skill descriptions are always on in every session. No hooks, no agents, no MCP servers. Agents read their contracts and briefs from files, never pasted into prompts. Task agents run only their task's tests; the full suite runs once, in the branch review. Every suite run goes through `scripts/tracks --suite`, which lets one run at a time per repository, so two plans in review never run their suites on the same local databases at once.

## Tests

```sh
tests/run
```

Runs every `tests/t-*.sh`, then the budget check, the template structure check and the engine harness (needs node).
