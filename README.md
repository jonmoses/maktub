# Maktub

A Claude Code plugin that takes an idea through design, plan, execution and ship with the fewest tokens that still buy independent review of every task. Specs are HTML with diagrams, plans are markdown with tracks that run in parallel, and shipped work leaves no stale documents behind.

## The four stages

- **Stage 1, `maktub:brainstorm`**: classifies the work (spike, bounded, architectural) on its own, asks only the questions that matter, and designs on pages shown beside the conversation, ending in an approved HTML spec at `docs/specs/<date>-<slug>.html`.
- **Stage 2, `maktub:plan`**: turns the spec into a linted markdown plan at `docs/plans/<date>-<slug>.md` with tracks, exact interfaces and a generated task graph.
- **Stage 3, `maktub:execute`**: runs the plan with a fresh implementer and an independent reviewer per task, a three-round fix cap, and a whole-branch review. Engine B is a Workflow script that runs tracks concurrently; Engine A is a sequential loop in the session.
- **Stage 4, `maktub:ship`**: moves the durable parts of the spec into `docs/PROJECT.html`, rewrites `docs/NOW.md` and `docs/BACKLOG.md`, deletes the spec and plan in the same commit, then merges or opens a PR.

`maktub:debug` handles bugs outside the stages: reproduce, isolate, one hypothesis, fix with a failing test first.

## Gates

| Stage | Presented | Default |
|---|---|---|
| brainstorm, approaches | The approaches page open beside the conversation, "A, B, or C?" | The recommended one. |
| brainstorm, spec written | The spec open beside the conversation, its path, "approve, or what to change?" | none; waits |
| plan, written | The plan rendered beside the conversation, lint result, tracks table, task count, agent count estimate, engine choice. | Engine B; A when three or fewer tasks or no Workflow tool. |
| execute, before launch | Branch name, worktrees to create, model tiers, "proceed?" | Tiers from the project agent. |
| execute, halt | The halted track, task and the exact question. Other tracks' status. | none; waits, then resumes |
| execute, done | Status table, deferred findings, final review verdict, "ship?" | Ship. |
| ship, start | Merge or PR. | PR when a remote exists, else merge. |
| ship, before commit | What moves where (diagram, constraints, deferred items), what is deleted, the backlog prune list. | Apply all; prune nothing without a yes. |

## How the pieces fit

```mermaid
flowchart TB
  U([You]) --> B[brainstorm skill]
  B --> S[docs/specs/date-slug.html]
  S --> P[plan skill]
  P --> M[docs/plans/date-slug.md]
  M --> X[execute skill]
  X --> SC[scripts: plan-lint, task-brief, tracks, review-package]
  X --> E{engine}
  E -->|B, default| W[workflows/engine.js via the Workflow tool]
  E -->|A, fallback| C[controller loop in the session]
  W --> AG[agents: implementer, reviewer, adjudicator, integrator, branch reviewer]
  C --> AG
  AG -. read .-> K[contracts/*.md]
  AG --> G[(git: plan branch, one branch and worktree per track)]
  G --> SH[ship skill]
  SH --> PJ[docs/PROJECT.html]
  SH --> N[docs/NOW.md]
  SH --> BL[docs/BACKLOG.md]
  SH -. deletes .-> S
  SH -. deletes .-> M
```

Figure 1. The four skills and what they read and write. Agents read contracts from files instead of receiving them in prompts, and ship deletes the spec and plan after moving their durable parts into PROJECT.html.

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
it classifies the work and leads to maktub:plan, maktub:execute and maktub:ship, each of which
presents the next decision. For bugs use maktub:debug. docs/NOW.md in a project says what is in
flight; read it before starting work there.
```

## Pages beside the conversation

Everything the user reviews is a page, never a wall of chat: `scripts/show FILE` opens an HTML file, or a markdown file rendered through `templates/view.html`, in a [terminal-browser](https://github.com/zenbu-labs/terminal-browser) pane split beside the conversation, and reloads it when it is already open. Rendered markdown lands in the repo's git-ignored `.maktub/view/`. Without terminal-browser it falls back to `open`; `MAKTUB_NO_OPEN=1` only prints the path.

## Cost

`claude plugin details maktub` reports about 376 always-on tokens added to every session: the five skill descriptions. No hooks, no agents, no MCP servers. Contracts, briefs and review packages are read by agents from files, never pasted into prompts.

## Tests

```sh
tests/run
```

Runs every `tests/t-*.sh`, then the budget check, the template structure check and the engine harness (needs node).
