# Sourced by every tests/t-*.sh. Bash only.
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
FIX=$ROOT/tests/fixtures
TMP=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/maktub-test.XXXXXX")" && pwd -P)
trap 'rm -rf "$TMP"' EXIT
_pass=0 _fail=0
assert_eq() { if [ "$1" = "$2" ]; then _pass=$((_pass + 1)); else _fail=$((_fail + 1)); echo "FAIL $3: expected [$1] got [$2]"; fi; }
assert_contains() { if [[ "$1" == *"$2"* ]]; then _pass=$((_pass + 1)); else _fail=$((_fail + 1)); echo "FAIL $3: missing [$2]"; fi; }
assert_not_contains() { if [[ "$1" != *"$2"* ]]; then _pass=$((_pass + 1)); else _fail=$((_fail + 1)); echo "FAIL $3: found [$2]"; fi; }
report() { echo "$(basename "$0"): $_pass passed, $_fail failed"; [ "$_fail" -eq 0 ]; }
make_repo() {
  local r="$TMP/repo-$RANDOM"
  mkdir -p "$r" && git -C "$r" init -q -b main
  [ -d "$FIX" ] && cp -R "$FIX/." "$r/"
  git -C "$r" add -A && git -C "$r" -c user.name=t -c user.email=t@t commit -q -m "fixtures" --allow-empty
  printf '%s\n' "$r"
}
