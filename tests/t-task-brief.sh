#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
r=$(make_repo)
out=$(bash "$ROOT/scripts/task-brief" "$r/valid.md" 1); st=$?
assert_eq 0 "$st" "exit 0"
assert_eq "$r/.maktub/valid/task-1-brief.md" "$out" "default output path"
brief=$(cat "$out")
assert_contains "$brief" "## Task 1: parser core" "starts at the heading"
assert_contains "$brief" "decoy heading inside a nested fence" "fenced text is part of the brief"
assert_not_contains "$brief" "## Task 2:" "stops before the next task"
assert_contains "$brief" "Test cases: an empty string returns an empty list." "holds the task body"
assert_contains "$brief" $'empty list.\n\n## Constraints\n1. Python 3.12 standard library only.' "constraints follow one blank line"
assert_eq "1. Python 3.12 standard library only." "$(tail -1 "$out")" "ends with the plan's constraints"
assert_not_contains "$brief" "## Review focus" "constraints stop at the next heading"
out=$(bash "$ROOT/scripts/task-brief" "$r/many.md" 1)
assert_contains "$(cat "$out")" "Body of task 1 only." "task 1 of many"
assert_eq "Body of task 1 only." "$(tail -1 "$out")" "no Constraints section: the brief ends with the task"
assert_not_contains "$(cat "$out")" "Body of task 10 only." "task 1 does not run into task 10"
out=$(bash "$ROOT/scripts/task-brief" "$r/many.md" 10)
assert_contains "$(cat "$out")" "Body of task 10 only." "task 10 found"
assert_not_contains "$(cat "$out")" "Body of task 1 only." "task 10 does not include task 1"
out=$(bash "$ROOT/scripts/task-brief" "$r/valid.md" 5 "$TMP/five.md")
assert_eq "$TMP/five.md" "$out" "explicit output path"
assert_contains "$(cat "$TMP/five.md")" "Test cases: no arguments returns 2." "last task runs to end of file"
bash "$ROOT/scripts/task-brief" "$r/valid.md" 9 2>/dev/null; assert_eq 3 $? "task inside a fence is not a task"
[ ! -e "$r/.maktub/valid/task-9-brief.md" ]; assert_eq 0 $? "no file left for a missing task"
bash "$ROOT/scripts/task-brief" "$r/valid.md" 2>/dev/null; assert_eq 2 $? "usage exits 2"
report
