#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
r=$(make_repo)
out=$(python3 "$ROOT/scripts/tracks" "$r/valid.md"); st=$?
assert_eq 0 "$st" "exit 0"
summary=$(printf '%s' "$out" | python3 -c '
import json, sys
d = json.load(sys.stdin)
for t in d["tracks"]: print(t["name"], t["kind"], [x["n"] for x in t["tasks"]], t["branch"], t["worktree"])')
assert_contains "$summary" "foundation foundation [1] fixture-valid $r" "foundation row"
assert_contains "$summary" "a parallel [2, 3] fixture-valid--a $r/.maktub/valid/wt/valid-a" "parallel row a"
assert_contains "$summary" "b parallel [4] fixture-valid--b $r/.maktub/valid/wt/valid-b" "parallel row b"
assert_contains "$summary" "integration integration [5] fixture-valid $r" "integration row"
top=$(printf '%s' "$out" | python3 -c '
import json, sys
d = json.load(sys.stdin)
print(d["branch"], "|", d["goals"])
print(d["tracks"][1]["tasks"])')
assert_contains "$top" "fixture-valid | ['Rows can be read from csv and json files.', 'Rows can be written back to csv.']" "branch and goals"
assert_contains "$top" "[{'n': 2, 'model': 'opus-low', 'brief': '$r/.maktub/valid/task-2-brief.md'}, {'n': 3, 'model': 'sonnet', 'brief': '$r/.maktub/valid/task-3-brief.md'}]" "tasks carry model and brief path"
[ ! -e "$r/.maktub/valid/task-2-brief.md" ]; assert_eq 0 $? "no briefs without --briefs"
briefed=$(python3 "$ROOT/scripts/tracks" "$r/valid.md" --briefs); assert_eq "$out" "$briefed" "--briefs prints the same JSON"
for n in 1 2 3 4 5; do [ -s "$r/.maktub/valid/task-$n-brief.md" ]; assert_eq 0 $? "brief $n written"; done
assert_eq "" "$(git -C "$r" branch --list 'fixture-valid--*')" "no branches without --create"
created=$(python3 "$ROOT/scripts/tracks" "$r/valid.md" --create); st=$?
assert_eq 0 "$st" "--create exits 0"
assert_eq "$out" "$created" "--create prints the same JSON"
assert_eq 2 "$(git -C "$r" branch --list 'fixture-valid--*' | wc -l | tr -d ' ')" "two branches created"
assert_eq "fixture-valid--a" "$(git -C "$r/.maktub/valid/wt/valid-a" branch --show-current)" "worktree a on its branch"
assert_eq "$(git -C "$r" rev-parse HEAD)" "$(git -C "$r/.maktub/valid/wt/valid-b" rev-parse HEAD)" "worktree b starts at HEAD"
again=$(python3 "$ROOT/scripts/tracks" "$r/valid.md" --create 2>&1); st=$?
assert_eq 0 "$st" "second --create exits 0"
assert_eq "$out" "$again" "second --create is silent and identical"
git -C "$r" worktree remove --force "$r/.maktub/valid/wt/valid-b" && mkdir "$r/.maktub/valid/wt/valid-b"
err=$(python3 "$ROOT/scripts/tracks" "$r/valid.md" --create 2>&1 >/dev/null); st=$?
assert_eq 1 "$st" "unregistered worktree directory exits 1"
assert_contains "$err" "$r/.maktub/valid/wt/valid-b" "error names the path"
mkdir "$r/.maktub/valid/wt/a"
old=$(python3 "$ROOT/scripts/tracks" "$r/valid.md")
assert_contains "$old" "\"worktree\": \"$r/.maktub/valid/wt/a\"" "a track worktree an earlier run named after the track alone is kept"
sed -i '' '/^\*\*Branch:\*\*/d' "$r/valid.md"
python3 "$ROOT/scripts/tracks" "$r/valid.md" 2>/dev/null; assert_eq 1 $? "no Branch line exits 1"
python3 "$ROOT/scripts/tracks" 2>/dev/null; assert_eq 2 $? "usage exits 2"
report
