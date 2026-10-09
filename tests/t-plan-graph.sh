#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
cp "$FIX/valid.md" "$TMP/g.md"
out=$(python3 scripts/plan-graph "$TMP/g.md"); st=$?
assert_eq 0 "$st" "exit 0"
assert_eq "5 tasks, 4 tracks" "$out" "summary line"
g=$(sed -n '/<!-- graph:start -->/,/<!-- graph:end -->/p' "$TMP/g.md")
assert_contains "$g" '```mermaid
flowchart LR
  subgraph foundation["foundation"]
    T1["1 parser core"]
  end
  subgraph a["a"]
    T2["2 csv reader"]
    T3["3 csv writer"]
  end
  subgraph b["b"]
    T4["4 json reader"]
  end
  subgraph integration["integration"]
    T5["5 cli"]
  end
  T1 --> T2
  T2 --> T3
  T1 --> T4
  T3 --> T5
  T4 --> T5
```' "generated graph"
assert_contains "$(sed -n '1,/## Task 1:/p' "$TMP/g.md")" "## Review focus" "text before the markers survives"
assert_contains "$(cat "$TMP/g.md")" 'git commit -m "Add cli"' "text after the markers survives"
before=$(cat "$TMP/g.md"); python3 scripts/plan-graph "$TMP/g.md" >/dev/null
assert_eq "$before" "$(cat "$TMP/g.md")" "idempotent"
cp "$FIX/many.md" "$TMP/m.md"
python3 scripts/plan-graph "$TMP/m.md" >/dev/null 2>&1; assert_eq 1 $? "missing markers exit 1"
printf '<!-- graph:start -->\n<!-- graph:end -->\n' >> "$TMP/m.md"
python3 scripts/plan-graph "$TMP/m.md" >/dev/null
assert_contains "$(cat "$TMP/m.md")" "T1 -.-> T2" "consecutive tasks without a dependency get a dotted edge"
python3 scripts/plan-graph "$TMP/none.md" 2>/dev/null; assert_eq 2 $? "missing plan exits 2"
report
