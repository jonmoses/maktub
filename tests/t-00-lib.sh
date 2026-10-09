#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
assert_eq 1 1 "assert_eq passes on equal"
assert_contains "abc" "b" "assert_contains finds a substring"
assert_not_contains "abc" "z" "assert_not_contains rejects a missing substring"
out=$(bash -c '. "'"$ROOT"'/tests/lib.sh"; assert_eq 1 2 "x"; report' 2>&1); st=$?
assert_eq 1 "$st" "report exits 1 after a failure"
assert_contains "$out" "FAIL x" "report names the failed assertion"
[ -d "$TMP" ]; assert_eq 0 $? "TMP exists"
assert_eq "$ROOT/tests/fixtures" "$FIX" "FIX points at the fixtures"
r=$(make_repo)
assert_eq "main" "$(git -C "$r" branch --show-current)" "make_repo is on main"
assert_eq 0 "$(git -C "$r" status --porcelain | wc -l | tr -d ' ')" "make_repo has committed everything"
report
