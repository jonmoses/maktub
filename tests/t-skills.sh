#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
stage() { case $1 in brainstorm) echo 1;; plan) echo 2;; execute) echo 3;; ship) echo 4;; esac; }
for d in skills/*/; do
  s=$(basename "$d"); f=$d/SKILL.md; body=$(cat "$f" 2>/dev/null)
  [ -f "$f" ]; assert_eq 0 $? "$s: SKILL.md exists"
  assert_eq "---" "$(head -1 "$f" 2>/dev/null)" "$s: frontmatter opens"
  assert_contains "$(sed -n '2,6p' "$f" 2>/dev/null)" "name: $s" "$s: name matches the directory"
  assert_contains "$(sed -n '2,6p' "$f" 2>/dev/null)" "description: " "$s: has a description"
  assert_not_contains "$body" "<style" "$s: no CSS"
  assert_not_contains "$body" "{--" "$s: no CSS variables"
  assert_not_contains "$body" "hooks.json" "$s: no hooks"
  k=$(stage "$s")
  if [ -n "$k" ]; then
    assert_contains "$body" "Stage $k of 4" "$s: opens with its stage"
    assert_contains "$body" "Gate" "$s: has a gate"
  fi
done
for s in brainstorm debug; do [ -f "skills/$s/SKILL.md" ]; assert_eq 0 $? "$s present"; done
b=$(cat skills/brainstorm/SKILL.md 2>/dev/null)
assert_contains "$b" "spike" "brainstorm: spike path"
assert_contains "$b" "bounded" "brainstorm: bounded path"
assert_contains "$b" "architectural" "brainstorm: architectural path"
assert_contains "$b" "scripts/new-spec" "brainstorm: starts the spec from the template"
assert_contains "$b" "open-questions" "brainstorm: checks open questions before approval"
assert_contains "$b" "maktub:plan" "brainstorm: hands to plan"
assert_not_contains "$b" "Agree?" "brainstorm: never asks the user to confirm the class"
assert_not_contains "$b" "design in chat" "brainstorm: designs are pages, not chat"
assert_contains "$b" "scripts/show" "brainstorm: shows pages beside the conversation"
d=$(cat skills/debug/SKILL.md 2>/dev/null)
assert_contains "$d" "failing test" "debug: fix with a failing test first"
assert_contains "$d" "hypothesis" "debug: one hypothesis"
p=$(cat skills/plan/SKILL.md 2>/dev/null)
[ -f skills/plan/SKILL.md ]; assert_eq 0 $? "plan present"
assert_contains "$p" "scripts/plan-lint" "plan: runs the lint"
assert_contains "$p" "scripts/plan-graph" "plan: generates the graph"
assert_contains "$p" "templates/plan.md" "plan: starts from the template"
assert_contains "$p" "foundation" "plan: track rules"
assert_contains "$p" "Review focus" "plan: review focus section"
assert_contains "$p" "Engine B" "plan: engine choice"
assert_contains "$p" "maktub:execute" "plan: hands to execute"
assert_contains "$p" "scripts/show" "plan: shows the plan beside the conversation"
x=$(cat skills/execute/SKILL.md 2>/dev/null)
[ -f skills/execute/SKILL.md ]; assert_eq 0 $? "execute present"
for w in scripts/plan-lint scripts/workspace scripts/task-brief scripts/tracks scripts/review-package workflows/engine.js contracts/implementer.md contracts/reviewer.md contracts/adjudicator.md progress.md constraints.md resumeFromRunId "Engine A" "Engine B" "Contract: " "Return only the contract's status block." fixCap maktub:ship; do
  assert_contains "$x" "$w" "execute: mentions $w"
done
assert_eq 1 "$(grep -c 'Implement Task N of' skills/execute/SKILL.md 2>/dev/null)" "execute: one dispatch template"
s=$(cat skills/ship/SKILL.md 2>/dev/null)
[ -f skills/ship/SKILL.md ]; assert_eq 0 $? "ship present"
for w in "merge or PR" PROJECT.html NOW.md BACKLOG.md "90 days" templates/project.html "git rm" "same commit" "gh pr create" "worktree remove" "worktree prune"; do
  assert_contains "$s" "$w" "ship: mentions $w"
done
report
