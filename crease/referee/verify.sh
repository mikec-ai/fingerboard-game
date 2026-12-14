#!/bin/sh
set -eu
cd "$(dirname "$0")"
unset PYTHONOPTIMIZE
export PYTHONDONTWRITEBYTECODE=1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
base=345f0e377b729ca39ffd2ac99aefe4f2331d1237
if [ -f ../../REVISION ]; then
  signals=../signals
else
  (cd ../.. && git archive "$base" -- crease/signals >"$tmp/base.tar")
  tar -C "$tmp" -xf "$tmp/base.tar"
  signals="$tmp/crease/signals"
fi
lean=$(command -v "${LEAN:-lean}")
"$lean" --version | grep 'version 4.19.0,'
"$lean" "$signals/AllPacket.lean"
"$lean" Mass.lean >"$tmp/reports"
cat "$tmp/reports"
test "$(grep -c "^'Crease.Referee" "$tmp/reports")" = 12
if grep -Ev "^'Crease.Referee.* (does not depend on any axioms|depends on axioms: \\[propext(, (Classical[.]choice, )?Quot[.]sound)?\\])$" "$tmp/reports"; then exit 1; fi
for check in density geometry radii price moments tilted; do
  python3 -B "$check.py"
done
python3 -B implementation.py "$signals"
python3 -B test_compiler.py "$signals"
if [ "${1:-}" = --long ]; then
  python3 -B "$signals/all-census.py" >"$tmp/actual"
  cmp "$tmp/actual" "$signals/all-census.csv"
  echo 'All 26 original four-policy rows reproduced.'
fi
