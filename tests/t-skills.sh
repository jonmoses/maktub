#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
stage() { case $1 in brainstorm) echo 1;; execute) echo 2;; ship) echo 3;; esac; }
for d in skills/*/; do
  s=$(basename "$d"); f=$d/SKILL.md; body=$(cat "$f" 2>/dev/null)
  [ -f "$f" ]; assert_eq 0 $? "$s: SKILL.md exists"
  assert_eq "---" "$(head -1 "$f" 2>/dev/null)" "$s: frontmatter opens"
  assert_contains "$(sed -n '2,6p' "$f" 2>/dev/null)" "name: $s" "$s: name matches the directory"
  assert_contains "$(sed -n '2,6p' "$f" 2>/dev/null)" "description: " "$s: has a description"
  assert_not_contains "$body" "<style" "$s: no CSS"
  assert_not_contains "$body" "{--" "$s: no CSS variables"
  assert_not_contains "$body" "hooks.json" "$s: no hooks"
  assert_not_contains "$body" "whole suite" "$s: never asks for the whole suite"
  assert_not_contains "$body" "Engine A" "$s: one engine"
  assert_not_contains "$body" "Engine B" "$s: one engine"
  assert_not_contains "$body" "maktub:plan" "$s: no plan stage"
  k=$(stage "$s")
  [ -z "$k" ] || assert_contains "$body" "Stage $k of 3" "$s: opens with its stage"
done
assert_eq "brainstorm debug execute ship" "$(ls skills | tr '\n' ' ' | sed 's/ $//')" "four skills, no plan skill"
b=$(cat skills/brainstorm/SKILL.md)
for w in spike bounded architectural Mockups "two to four options" AskUserQuestion scripts/show scripts/plan-lint templates/plan.md '**Model:**' '**Test:**' '**Suite:**' "every platform the plan touches" opus-medium foundation "Review focus" "gtw goal add" "Approve to start the run" maktub:execute; do
  assert_contains "$b" "$w" "brainstorm: mentions $w"
done
assert_not_contains "$b" "Agree?" "brainstorm: never asks the user to confirm the class"
assert_not_contains "$b" "new-spec" "brainstorm: no separate spec"
x=$(cat skills/execute/SKILL.md)
for w in scripts/plan-lint scripts/workspace "scripts/tracks <plan> --briefs" workflows/engine.js maktub:engine progress.md resumeFromRunId "done:" "reviewed:" "merged:" "answers:" "gtw note" "gtw goal done" "Ship: merge, PR, or not yet?" maktub:ship 'suite: "$P/scripts/tracks --suite <plan>"' 'run `$P/scripts/tracks --suite <plan>` once' "repeat steps 1.1 and 1.5" "is reviewed again" "Four tracks run at once" "a copy of" 'W=$WS/wt/$(basename $WS)' "mid-run included" "Launch the engine unedited" "the Fable branch review included"; do
  assert_contains "$x" "$w" "execute: mentions $w"
done
for w in Proceed constraints.md adjudicator fixCap task-brief "models:" "T.suite" "three tracks" 'scriptPath: $P'; do
  assert_not_contains "$x" "$w" "execute: no $w"
done
s=$(cat skills/ship/SKILL.md)
for w in PROJECT.html NOW.md BACKLOG.md templates/project.html "git rm" "same commit" "gh pr create" "worktree remove" "worktree prune" 'gtw note ""' "gtw status done" "A plan without \`## Design\`" 'scripts/show docs/PROJECT.html' "any earlier plan this branch carries" 'each worktree under `$WS/wt`' "if the default branch moved" 'git merge <default branch>' 'scripts/tracks --suite <plan>'; do
  assert_contains "$s" "$w" "ship: mentions $w"
done
assert_not_contains "$s" "90 days" "ship: no prune list"
d=$(cat skills/debug/SKILL.md)
assert_contains "$d" "failing test" "debug: fix with a failing test first"
assert_contains "$d" "hypothesis" "debug: one hypothesis"
assert_contains "$d" "the tests of every file you touched" "debug: tests the touched code"
report
