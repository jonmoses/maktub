# <Title>

**Branch:** <slug>
**Suite:** <the project's full test command>

## Goal
- <an outcome the user can check; one to four bullets>

## Design
<a Mermaid figure with real names and a numbered caption>

| Component | Responsibility | Depends on |
|---|---|---|

<how the parts call each other>

## Interfaces
<exact names, signatures, file formats, messages>

## Constraints
1. <one-line rule with exact values>

## Review focus
<at most five lines: an input or condition no test exercises, and the behaviour a reasonable person expects>

## Out of scope

## Tracks
| Track | Tasks | Runs |
|---|---|---|
| foundation | 1, 2 | first, alone |
| <name> | 3, 4 | in parallel |
| <name> | 5 | in parallel |
| integration | 6 | last, alone |

## Task N: <name>

**Track:** <name>
**Model:** sonnet | opus-low | opus-medium
**Depends on:** none | Task a, Task b
**Files:**
- Create: exact/path
- Modify: exact/path
- Test: exact/path
**Interfaces:**
- Produces: `name(signature)`
- Consumes: `name` from an earlier task, or none
**Test:** `<a command that runs only this task's tests>`

<What to build: every name, path, value and message exact.>
<Test cases, one line each: the input and the expected result.>
<Code only where the algorithm is the point.>
