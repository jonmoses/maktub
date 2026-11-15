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
# Choosing a browser: a fake terminal-browser serves `ls` JSON and logs every other call.
fake="$TMP/fakebin"; mkdir -p "$fake"
cat > "$fake/terminal-browser" <<'FAKE'
#!/usr/bin/env bash
if [ "$1" = ls ]; then cat "$FAKE_LS"; else printf '%s\n' "$*" >> "$TB_LOG"; fi
FAKE
chmod +x "$fake/terminal-browser"
page="$r/page.html"; url="file://$page"
browser() { # key tab-or-null parentTty url-of-its-one-tab inCurrentTab
  printf '{"key":"%s","pane":{"tab":%s,"pane":null},"parentTty":"%s","inCurrentTab":%s,"tabs":[{"id":3,"url":"%s"}]}' "$1" "$2" "$3" "$5" "$4"
}
pick() { # browsers-json... ; prints the logged terminal-browser calls
  local IFS=,; printf '{"browsers":[%s]}' "$*" > "$TMP/ls.json"; : > "$TMP/tb.log"
  PATH="$fake:$PATH" GHOSTTWRITER_SURFACE= FAKE_LS="$TMP/ls.json" TB_LOG="$TMP/tb.log" MAKTUB_NO_OPEN= MAKTUB_CALLER_TTY=/dev/ttys006 \
    bash "$ROOT/scripts/show" "$page" >/dev/null
  head -1 "$TMP/tb.log"
}
assert_eq "action --browser 1-1 --tab 3 --follow -- reload" \
  "$(pick "$(browser 1-1 '"t:1"' /dev/ttys001 "$url" true)")" "open here: reloads its tab"
assert_eq "action --browser 1-11 --tab 3 --follow -- reload" \
  "$(pick "$(browser 1-11 null /dev/ttys006 "$url" false)")" "open in this conversation's browser with no tab: reloads"
assert_eq "new-tab --browser 1-12 $page" \
  "$(pick "$(browser 1-12 null /dev/ttys006 file:///other.html false)")" "this conversation's browser, tab unknown: new tab in it"
assert_eq "new-tab --browser 1-12 $page" \
  "$(pick "$(browser 1-10 null /dev/ttys006 file:///o.html false)" "$(browser 1-12 null /dev/ttys006 file:///p.html false)" "$(browser 1-9 null /dev/ttys006 file:///q.html false)")" "several: the newest"
assert_eq "new-tab $page" \
  "$(pick "$(browser 1-4 null /dev/ttys099 file:///other.html false)")" "another terminal's browser: a new split"
assert_eq "new-tab $page" \
  "$(pick "$(browser 1-5 null /dev/ttys099 "$url" false)")" "another terminal's browser with the page: not reused"
assert_eq "new-tab $page" "$(pick)" "no browsers: a new split"
# Ghosttwriter: a fake gtw logs its arguments; GTW_EXIT sets its exit code.
cat > "$fake/gtw" <<'FAKE'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$GTW_LOG"; exit "${GTW_EXIT:-0}"
FAKE
chmod +x "$fake/gtw"
gshow() { # gtw-exit-code surface file; prints show's stdout
  : > "$TMP/gtw.log"; : > "$TMP/tb.log"; printf '{"browsers":[]}' > "$TMP/ls.json"
  PATH="$fake:$PATH" GTW_LOG="$TMP/gtw.log" GTW_EXIT="$1" GHOSTTWRITER_SURFACE="$2" FAKE_LS="$TMP/ls.json" TB_LOG="$TMP/tb.log" MAKTUB_NO_OPEN= MAKTUB_CALLER_TTY=/dev/ttys006 \
    bash "$ROOT/scripts/show" "$3"
}
rm -rf "$r/.maktub/view"
out=$(gshow 0 S1 "$r/docs/plan.md")
assert_eq "$r/docs/plan.md" "$out" "ghosttwriter: prints the markdown file's own path"
assert_eq "show $r/docs/plan.md --pane" "$(cat "$TMP/gtw.log")" "ghosttwriter: gtw show FILE --pane"
[ ! -e "$r/.maktub/view/plan.html" ]; assert_eq 0 $? "ghosttwriter: markdown is not rendered"
assert_eq "" "$(cat "$TMP/tb.log")" "ghosttwriter: terminal-browser is not called"
out=$(cd "$r" && gshow 0 S1 docs/plan.md); assert_eq "$r/docs/plan.md" "$out" "ghosttwriter: a relative path is made absolute"
out=$(gshow 3 S1 "$r/docs/plan.md")
assert_eq "$r/.maktub/view/plan.html" "$out" "gtw fails: falls back to the rendered page"
assert_eq "new-tab $r/.maktub/view/plan.html" "$(head -1 "$TMP/tb.log")" "gtw fails: terminal-browser opens it"
out=$(gshow 0 "" "$r/page.html")
assert_eq "" "$(cat "$TMP/gtw.log")" "no surface: gtw is not called"
out=$(GHOSTTWRITER_SURFACE=S1 PATH="$fake:$PATH" GTW_LOG="$TMP/gtw.log" bash "$ROOT/scripts/show" "$r/page.html")
assert_eq "" "$(cat "$TMP/gtw.log")" "MAKTUB_NO_OPEN: gtw is not called"
report
