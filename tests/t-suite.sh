#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
r=$(make_repo)
plan() { sed "s|^\*\*Suite:\*\*.*|**Suite:** $2|" "$r/valid.md" > "$1"; }
suite() { python3 "$ROOT/scripts/tracks" --suite "$@"; }
plan "$r/ok.md" 'pwd; echo ran'
out=$(cd "$TMP" && suite "$r/ok.md" 2>&1); st=$?
assert_eq 0 "$st" "a passing suite exits 0"
assert_eq "$r"$'\nran\nsuite: exit 0' "$out" "runs the Suite command at the plan's worktree root and prints the exit code"
plan "$r/bad.md" 'echo before; exit 3'
out=$(suite "$r/bad.md" 2>&1); assert_eq 3 $? "a failing suite passes its exit code through"
assert_contains "$out" "suite: exit 3" "prints the failing exit code"
[ -f "$r/.maktub/suite.lock" ]; assert_eq 0 $? "the lock sits in the repository's .maktub"
assert_eq "*" "$(cat "$r/.maktub/.gitignore")" ".maktub stays git-ignored"
# two runs from two worktrees of one repository never overlap
plan "$r/slow.md" "echo start >> $TMP/log; sleep 1; echo end >> $TMP/log"
git -C "$r" add -A && git -C "$r" -c user.name=t -c user.email=t@t commit -q -m plans
git -C "$r" worktree add -q "$TMP/wt" -b other
suite "$r/slow.md" >/dev/null 2>&1 & a=$!
sleep 0.3
second=$(suite "$TMP/wt/slow.md" 2>&1 >/dev/null)
wait $a
assert_eq "start end start end" "$(tr '\n' ' ' < "$TMP/log" | sed 's/ $//')" "a second run waits for the first"
assert_contains "$second" "suite: waiting for another run in this repository" "the waiting run says why it waits"
# a killed run frees the lock
plan "$r/hang.md" 'sleep 30'
suite "$r/hang.md" >/dev/null 2>&1 & h=$!
sleep 0.3; pkill -P $h 2>/dev/null; kill $h 2>/dev/null; wait $h 2>/dev/null
out=$(suite "$r/ok.md" 2>&1); assert_not_contains "$out" "waiting" "a killed run leaves no stale lock"
sed '/^\*\*Suite:\*\*/d' "$r/valid.md" > "$r/none.md"
out=$(suite "$r/none.md" 2>&1); assert_eq 1 $? "a plan without a Suite line exits 1"
assert_eq "$r/none.md: no **Suite:** line" "$out" "and says so, with no exit line"
suite 2>/dev/null; assert_eq 2 $? "usage exits 2"
out=$(python3 "$ROOT/scripts/tracks" "$r/ok.md"); assert_not_contains "$out" "suite: exit" "without --suite nothing runs"
rm -rf "$ROOT/scripts/__pycache__"; suite "$r/ok.md" >/dev/null 2>&1
[ ! -d "$ROOT/scripts/__pycache__" ]; assert_eq 0 $? "writes no bytecode into the plugin"
report
