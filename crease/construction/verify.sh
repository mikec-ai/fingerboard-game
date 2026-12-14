#!/bin/sh
# Core verification needs only Node, Python and the Lean 4.19.0 distribution.
set -eu
cd "$(dirname "$0")"
LEAN=$(command -v "${LEAN:-lean}")
export LEAN
version=$("$LEAN" --version)
echo "$version"
case "$version" in
  *"version 4.19.0,"*) ;;
  *) echo "Use Lean 4.19.0 for this reproduction." >&2; exit 1;;
esac
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
export LEAN_PATH="$build"
audit() {
  count=$1; src=$2; shift 2
  : >"$build/reports"
  for m in "$@"; do
    cp "$src/$m.lean" "$build/"
    (cd "$build" && "$LEAN" -o "$m.olean" "$m.lean") >>"$build/reports" 2>&1 ||
      { cat "$build/reports"; exit 1; }
  done
  cat "$build/reports"
  test "$(grep -c "^'Crease" "$build/reports")" -eq "$count"
  if grep -Ev "^'Crease.* (does not depend on any axioms|depends on axioms: \[propext(, (Classical[.]choice, )?Quot[.]sound)?\])$" "$build/reports"; then
    echo "Unexpected Lean diagnostic or dependency." >&2; exit 1
  fi
  echo "$count dependency reports checked."
}
audit 53 ../reset Potential Geometry Counts Scores Full Blocks Sharp Colors Partial Result Examples
audit 50 . FiniteBridge Finite FiniteParity FiniteChecks FiniteLattice FinitePacking FiniteSweep FiniteGain
if [ "${1:-}" = "--transfer" ] || [ "${1:-}" = "--universal" ] || [ "${1:-}" = "--strict" ]; then
  audit 35 ../transfer TipContact DyadicCriterion AffineLift Progressions Periodic IncreasingGaps FillerSweep MixedBlock
fi
if [ "${1:-}" = "--universal" ] || [ "${1:-}" = "--strict" ]; then
  audit 47 ../universal CoverCells MixedPass MixedBatch LiveOrbit FastPrice FastPeriodic FastPair FastWindow FastBad FastLower FastCriterion
  node ../universal/fast.audit.mjs
fi
if [ "${1:-}" = "--strict" ]; then
  audit 19 ../strict StrictPath StrictPrice StrictWindows StrictMarks StrictGrowth
  audit 26 ../strict FibMachine FibPrefix FibRays FibSigns FibGuard FibEntry FibRange FibNet FibCarrier
  node ../strict/fib.audit.mjs
fi
if [ "${1:-}" = "--proof" ]; then exit 0; fi
node --test ./*.test.mjs
python3 -E audit.py
node grid.audit.mjs
