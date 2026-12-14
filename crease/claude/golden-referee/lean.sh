#!/bin/sh
# Rebuild Codex's Lean files from source in a private build directory (nothing is
# written into Codex's tree) and print axiom reports for the headline theorems.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
SRC=${CODEX:-/Users/collier/projects/fingerboard-game-codex/crease}
LEAN="$HOME/.elan/bin/lean +leanprover/lean4:v4.19.0"
build="$here/lean-build"; [ -n "${SKIP:-}" ] || rm -rf "$build"; mkdir -p "$build"
export LEAN_PATH="$build"
one() { [ -z "${SKIP:-}" ] || return 0; cp "$1/$2.lean" "$build/"; (cd "$build" && $LEAN -o "$2.olean" "$2.lean") > "$build/$2.log" 2>&1 || { echo "FAILED $2"; cat "$build/$2.log"; exit 1; }; echo "built $2 ($(grep -c "^'Crease" "$build/$2.log" || true) axiom reports)"; }
for m in Potential Geometry Counts Scores Full Blocks Sharp Colors Partial Result; do one "$SRC/reset" $m; done
for m in FiniteBridge Finite FiniteParity FiniteLattice FinitePacking FiniteSweep FiniteGain; do one "$SRC/construction" $m; done
for m in TipContact AffineLift Progressions IncreasingGaps FillerSweep MixedBlock; do one "$SRC/transfer" $m; done
for m in CoverCells MixedPass MixedBatch LiveOrbit FastPrice FastPeriodic FastPair FastWindow; do one "$SRC/universal" $m; done
for m in StrictPath StrictPrice StrictWindows StrictMarks StrictGrowth FibMachine FibPrefix FibRays FibSigns FibGuard FibEntry FibRange FibNet FibCarrier; do one "$SRC/strict" $m; done
cat "$build"/Strict*.log "$build"/Fib[A-DF-Z]*.log "$build"/FibEntry.log > "$here/out-lean-axioms.txt"
echo "files containing 'sorry' or 'axiom ' or 'native_decide':"; grep -lE "sorry|^axiom |native_decide|unsafe|implemented_by" "$build"/*.lean || echo "  none"
cp "$here/Headline.lean" "$build/"; (cd "$build" && $LEAN Headline.lean) | tee "$here/out-lean-headline.txt"
cp "$SRC/strict/FibExport.lean" "$build/"; (cd "$build" && $LEAN --run FibExport.lean) > "$here/out-lean-export.txt"
node "$here/lean-cross.mjs"
