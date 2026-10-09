#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
export MAKTUB_NO_OPEN=1
today=$(date +%F)
out=$(bash "$ROOT/scripts/new-spec" my-thing "$TMP/docs"); st=$?
assert_eq 0 "$st" "exit 0"
assert_eq "$TMP/docs/specs/$today-my-thing.html" "$out" "path"
html=$(cat "$out")
assert_contains "$html" "<title>my thing</title>" "title from slug"
assert_contains "$html" "content=\"$today\"" "date meta"
assert_contains "$html" 'name="spec-status" content="draft"' "draft status"
assert_not_contains "$html" "{{" "no placeholders left"
bash "$ROOT/scripts/new-spec" my-thing "$TMP/docs" 2>/dev/null; assert_eq 1 $? "existing file exits 1"
bash "$ROOT/scripts/new-spec" "My Thing" "$TMP/docs" 2>/dev/null; assert_eq 2 $? "bad slug exits 2"
bash "$ROOT/scripts/new-spec" 2>/dev/null; assert_eq 2 $? "usage exits 2"
ids="goal context architecture data-flow components interfaces constraints testing out-of-scope open-questions"
for id in $ids; do assert_contains "$html" "<section id=\"$id\"" "section $id present"; done
report
