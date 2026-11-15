#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
assert_eq "implementer.md integrator.md reviewer.md" "$(ls contracts | tr '\n' ' ' | sed 's/ $//')" "three contracts, no adjudicator"
for c in implementer reviewer integrator; do
  f=contracts/$c.md
  assert_contains "$(cat "$f" 2>/dev/null)" "You never dispatch subagents." "$c: no subagents line"
  assert_contains "$(tail -8 "$f" 2>/dev/null)" '```json' "$c: ends with the return block"
done
i=$(cat contracts/implementer.md)
for w in '"DONE|BLOCKED|NEEDS_CONTEXT"' '"deviations"' 'git rev-parse HEAD' 'never the full suite' 'Suite:' 'Findings:' 'Task N: ' 'write no report file' '`red`' '"red"' 'before you implement' "The message is the brief's when it gives one" 'Briefs:' 'a test that fails first' 'every test you ran passes' 'never a deviation'; do
  assert_contains "$i" "$w" "implementer: $w"
done
for w in DONE_WITH_CONCERNS constraints.md '"report"' '"concerns"'; do assert_not_contains "$i" "$w" "implementer: no $w"; done
r=$(cat contracts/reviewer.md)
for w in '"plan_conflict"' '"suite"' 'Range:' 'Briefs:' 'Suite:' 'Fixed after track reviews' 'Answer to your earlier question:' 'do not raise it again' 'Red:' 'fail without the change'; do
  assert_contains "$r" "$w" "reviewer: $w"
done
for w in cannot_verify minor strengths verdicts "Findings file"; do assert_not_contains "$r" "$w" "reviewer: no $w"; done
g=$(cat contracts/integrator.md)
assert_contains "$g" '"conflicts"' "integrator conflicts"
assert_contains "$g" "You run no tests" "integrator runs no tests"
assert_not_contains "$g" '"suite"' "integrator returns no suite"
tests/budget | grep -q 'over budget: contracts' && assert_eq 0 1 "a contract is over budget"
report
