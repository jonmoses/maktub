#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 2
out=$(python3 - "$FIX" "$TMP" <<'EOF'
import sys; sys.path.insert(0, 'scripts')
import planlib as pl
fix, tmp = sys.argv[1], sys.argv[2]
p = pl.parse(f'{fix}/valid.md')
print('tasks', [t.n for t in p.tasks])
print('tracks', [(tr.name, tr.tasks) for tr in p.tracks])
print('suite', p.suite, 'branch', p.branch, 'goals', p.goals)
t1, t2, t5 = p.tasks[0], p.tasks[1], p.tasks[4]
print('t1', t1.track, t1.model, t1.test, t1.depends, t1.files, t1.produces, t1.consumes, sorted(t1.present))
print('t2', t2.track, t2.depends, t2.consumes)
print('t5', t5.track, t5.depends)
print('decoy', 'decoy' in p.prose)
print('many', len(pl.parse(f'{fix}/many.md').tasks))
crlf = f'{tmp}/crlf.md'
open(crlf, 'w', newline='').write(open(f'{fix}/valid.md').read().replace('\n', '\r\n'))
c = pl.parse(crlf)
print('crlf', len(c.tasks), c.tasks[0].track, c.tasks[0].model, c.tasks[0].depends, c.branch, c.suite)
fenced = f'{tmp}/fenced.md'
open(fenced, 'w').write(open(f'{fix}/valid.md').read().replace('## Design', '```text\n- not a goal\n```\n\n## Design'))
print('fenced', pl.parse(fenced).goals)
print('models', pl.MODELS, 'fields', pl.FIELDS)
print('kind', pl.kind('foundation'), pl.kind('a'), pl.kind('integration'))
print('ident', pl.ident('parse(path) -> Plan'), pl.ident('scripts/workspace PLAN'), pl.ident('Row'))
print('overlap', pl.files_overlap('src/x/', 'src/x/a.py'), pl.files_overlap('src/x.py:10-20', 'src/x.py'), pl.files_overlap('src/x', 'src/xy'))
print('root', pl.repo_root(f'{fix}/valid.md') == sys.argv[1].rsplit('/tests/', 1)[0])
EOF
)
assert_contains "$out" "tasks [1, 2, 3, 4, 5]" "five tasks, decoy heading in a fence ignored"
assert_contains "$out" "tracks [('foundation', [1]), ('a', [2, 3]), ('b', [4]), ('integration', [5])]" "tracks table"
assert_contains "$out" "suite python3 -m pytest branch fixture-valid goals ['Rows can be read from csv and json files.', 'Rows can be written back to csv.']" "header fields and goals"
assert_contains "$out" "t1 foundation sonnet python3 -m pytest tests/test_core.py [] ['src/core.py', 'tests/test_core.py'] ['parse(text) -> list[Row]', 'Row', 'name', 'value'] [] ['Depends on', 'Files', 'Interfaces', 'Model', 'Test', 'Track']" "task 1 fields"
assert_contains "$out" "t2 a [1] ['parse', 'Row']" "task 2 depends and consumes"
assert_contains "$out" "t5 integration [3, 4]" "task 5 depends on two tasks"
assert_contains "$out" "decoy False" "text inside a nested fence is not prose"
assert_contains "$out" "many 11" "eleven tasks parsed"
assert_contains "$out" "crlf 5 foundation sonnet [] fixture-valid python3 -m pytest" "CRLF plan parses the same"
assert_contains "$out" "fenced ['Rows can be read from csv and json files.', 'Rows can be written back to csv.']" "a bullet inside a fence is not a goal"
assert_contains "$out" "models ('sonnet', 'opus-low', 'opus-medium') fields ('Track', 'Model', 'Depends on', 'Files', 'Interfaces', 'Test')" "constants"
assert_contains "$out" "kind foundation parallel integration" "kind"
assert_contains "$out" "ident parse scripts/workspace Row" "ident"
assert_contains "$out" "overlap True True False" "files_overlap"
assert_contains "$out" "root True" "repo_root is the git toplevel"
report
