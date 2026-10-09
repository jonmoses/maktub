#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
r=$(make_repo)
out=$(bash "$ROOT/scripts/workspace" "$r/valid.md"); st=$?
assert_eq 0 "$st" "exit 0"
assert_eq "$r/.maktub/valid" "$out" "prints the workspace path"
[ -d "$out" ]; assert_eq 0 $? "creates the directory"
assert_eq "*" "$(cat "$r/.maktub/.gitignore")" ".maktub ignores itself"
assert_eq "" "$(git -C "$r" status --porcelain)" "nothing shows up in git status"
out2=$(bash "$ROOT/scripts/workspace" "$r/valid.md")
assert_eq "$out" "$out2" "idempotent"
bash "$ROOT/scripts/workspace" "$r/nope.md" 2>/dev/null; assert_eq 2 $? "missing plan exits 2"
bash "$ROOT/scripts/workspace" 2>/dev/null; assert_eq 2 $? "no argument exits 2"
git -C "$r" worktree add -q "$r/.maktub/valid/wt/plan" -b plan-wt
wt=$(bash "$ROOT/scripts/workspace" "$r/.maktub/valid/wt/plan/valid.md")
assert_eq "$r/.maktub/valid" "$wt" "a plan inside a linked worktree maps to the main checkout's workspace"
report
