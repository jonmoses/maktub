#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
r=$(make_repo); cd "$r" || exit 2
g() { git -c user.name=t -c user.email=t@t "$@"; }
base=$(git rev-parse HEAD)
echo one > one.txt; g add one.txt; g commit -q -m "add one"
echo two > two.txt; g add two.txt; g commit -q -m "add two"
head=$(git rev-parse HEAD)
out=$(bash "$ROOT/scripts/review-package" valid.md "$base" "$head"); st=$?
assert_eq 0 "$st" "exit 0"
assert_eq "$r/.maktub/valid/review-${base:0:7}..${head:0:7}.diff" "$out" "default path names both commits"
pkg=$(cat "$out")
assert_contains "$pkg" "add one" "log has the first commit"
assert_contains "$pkg" "add two" "log has the second commit"
assert_contains "$pkg" "two.txt | 1 +" "stat"
assert_contains "$pkg" "+two" "diff body"
out=$(bash "$ROOT/scripts/review-package" valid.md "$base" HEAD "$TMP/p.diff")
assert_eq "$TMP/p.diff" "$out" "explicit output path"
bash "$ROOT/scripts/review-package" valid.md "$head" "$head" 2>/dev/null; assert_eq 3 $? "empty range exits 3"
g switch -q -c other "$base"; echo o > o.txt; g add o.txt; g commit -q -m "other"
bash "$ROOT/scripts/review-package" valid.md "$head" HEAD 2>/dev/null; assert_eq 3 $? "non-descendant exits 3"
bash "$ROOT/scripts/review-package" valid.md "$base" HEAD "$TMP/x.diff" >/dev/null 2>&1
bash "$ROOT/scripts/review-package" valid.md HEAD "$base" "$TMP/none.diff" 2>/dev/null; assert_eq 3 $? "reversed range exits 3"
[ ! -e "$TMP/none.diff" ]; assert_eq 0 $? "nothing written on failure"
bash "$ROOT/scripts/review-package" valid.md nope HEAD 2>/dev/null; assert_eq 2 $? "bad ref exits 2"
bash "$ROOT/scripts/review-package" valid.md "$base" 2>/dev/null; assert_eq 2 $? "usage exits 2"
mkdir "$TMP/norepo" && cp valid.md "$TMP/norepo/" && cd "$TMP/norepo" || exit 2
bash "$ROOT/scripts/review-package" valid.md "$base" "$head" 2>/dev/null; assert_eq 2 $? "outside a repository exits 2"
report
