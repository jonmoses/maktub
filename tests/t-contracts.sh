#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
for c in implementer reviewer adjudicator integrator; do
  f=contracts/$c.md
  [ -f "$f" ]; assert_eq 0 $? "$f exists"
  assert_contains "$(cat "$f" 2>/dev/null)" "You never dispatch subagents." "$c: no subagents line"
  assert_contains "$(tail -20 "$f" 2>/dev/null)" '```json' "$c: ends with the return block"
done
assert_contains "$(cat contracts/implementer.md 2>/dev/null)" '"DONE_WITH_CONCERNS"' "implementer statuses"
assert_contains "$(cat contracts/implementer.md 2>/dev/null)" 'git rev-parse HEAD' "implementer records base"
assert_contains "$(cat contracts/reviewer.md 2>/dev/null)" '"plan_conflict"' "reviewer plan_conflict"
assert_contains "$(cat contracts/reviewer.md 2>/dev/null)" '"cannot_verify"' "reviewer cannot_verify"
assert_contains "$(cat contracts/reviewer.md 2>/dev/null)" 'severity file:line what' "findings file format"
assert_contains "$(cat contracts/adjudicator.md 2>/dev/null)" '"load_bearing"' "adjudicator load_bearing"
assert_contains "$(cat contracts/integrator.md 2>/dev/null)" '"conflicts"' "integrator conflicts"
tests/budget | grep -q 'over budget: contracts' && assert_eq 0 1 "a contract is over budget"
report
