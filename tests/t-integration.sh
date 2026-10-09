#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
for ref in $(grep -ohE 'scripts/[a-z-]+' skills/*/SKILL.md | sort -u); do
  [ -f "$ref" ]; assert_eq 0 $? "$ref referenced by a skill exists"
done
for ref in $(grep -ohE 'contracts/[a-z]+\.md' skills/*/SKILL.md | sort -u); do
  [ -f "$ref" ]; assert_eq 0 $? "$ref referenced by a skill exists"
done
[ -f workflows/engine.js ]; assert_eq 0 $? "engine present"
assert_not_contains "$(tests/budget)" "missing:" "every budgeted file exists"
out=$(claude plugin validate --strict . 2>&1); assert_eq 0 $? "plugin validates strictly: $out"
plan=docs/plans/2026-10-08-maktub-v1.md
out=$(python3 scripts/plan-lint "$plan"); assert_eq 0 $? "this plan lints clean: $out"
cp "$plan" "$TMP/plan.md"; python3 scripts/plan-graph "$TMP/plan.md" >/dev/null
assert_eq "" "$(diff "$plan" "$TMP/plan.md")" "this plan's graph is the generated one"
r=$(cat README.md 2>/dev/null)
assert_contains "$r" "Development workflow: Maktub." "README has the CLAUDE.md paragraph"
assert_contains "$r" "Stage" "README names the stages"
assert_contains "$r" '```mermaid' "README has the architecture figure"
assert_contains "$(cat docs/PROJECT.html)" '<section id="talk"' "PROJECT.html has every section of the template"
assert_contains "$(cat /Users/jonmoses/.claude/CLAUDE.md 2>/dev/null)" "Development workflow: Maktub." "global CLAUDE.md paragraph"
assert_eq "" "$(git ls-files | grep __pycache__)" "no bytecode is tracked"
rm -rf scripts/__pycache__; python3 scripts/plan-lint "$plan" >/dev/null; python3 scripts/plan-graph "$TMP/plan.md" >/dev/null; python3 scripts/tracks "$plan" >/dev/null
[ ! -d scripts/__pycache__ ]; assert_eq 0 $? "the scripts write no bytecode into the plugin"
report
