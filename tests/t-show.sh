#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
export MAKTUB_NO_OPEN=1
r=$(make_repo); mkdir -p "$r/docs"
printf '<!doctype html><title>x</title>' > "$r/page.html"
out=$(bash "$ROOT/scripts/show" "$r/page.html"); st=$?
assert_eq 0 "$st" "html: exit 0"
assert_eq "$r/page.html" "$out" "html: prints the absolute path of the file itself"
printf '# My plan\n\nA <b>tag</b> & more.\n\n```mermaid\ngraph TD\n  a-->b\n```\n' > "$r/docs/plan.md"
out=$(bash "$ROOT/scripts/show" "$r/docs/plan.md"); st=$?
assert_eq 0 "$st" "md: exit 0"
assert_eq "$r/.maktub/view/plan.html" "$out" "md: rendered into the repo's .maktub/view"
html=$(cat "$out" 2>/dev/null)
assert_contains "$html" "<title>My plan</title>" "md: title from the first heading"
assert_contains "$html" "A &lt;b&gt;tag&lt;/b&gt; &amp; more." "md: source is escaped"
assert_contains "$html" "cdn.jsdelivr.net/npm/marked@15.0.7/marked.min.js" "md: marked pinned"
assert_contains "$html" "cdn.jsdelivr.net/npm/mermaid@11.4.1/dist/mermaid.min.js" "md: mermaid pinned"
assert_contains "$html" "suppressErrorRendering" "md: mermaid errors suppressed"
assert_not_contains "$html" "{{" "md: no placeholders left"
assert_eq "*" "$(cat "$r/.maktub/.gitignore" 2>/dev/null)" "md: view dir is git-ignored"
out=$(cd "$r" && bash "$ROOT/scripts/show" docs/plan.md); assert_eq "$r/.maktub/view/plan.html" "$out" "md: relative path resolves"
mkdir -p "$TMP/loose"; printf 'no heading\n' > "$TMP/loose/n.md"
out=$(bash "$ROOT/scripts/show" "$TMP/loose/n.md"); assert_eq "$TMP/loose/.maktub/view/n.html" "$out" "md outside a repo: renders beside the file"
assert_contains "$(cat "$out" 2>/dev/null)" "<title>n</title>" "md without a heading: title from the file name"
bash "$ROOT/scripts/show" "$r/nope.md" 2>/dev/null; assert_eq 2 $? "missing file exits 2"
bash "$ROOT/scripts/show" 2>/dev/null; assert_eq 2 $? "usage exits 2"
assert_contains "$(cat "$ROOT/scripts/new-spec")" '/show" "$out"' "new-spec opens through show"
report
