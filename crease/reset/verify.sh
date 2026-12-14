#!/bin/sh
# Run from any working directory. Only the optional UI check uses npm modules.
set -eu
cd "$(dirname "$0")"
LEAN=${LEAN:-lean}
LEAN=$(command -v "$LEAN")
export LEAN
version=$("$LEAN" --version)
echo "$version"
case "$version" in
  *"version 4.19.0,"*) ;;
  *) echo "Use Lean 4.19.0 for this reproduction." >&2; exit 1;;
esac
build=$(mktemp -d)
export LEAN_PATH="$build"
# Use a clean directory. Neighboring .olean files from earlier builds are ignored.
for m in Potential Geometry Counts Scores Full Blocks Sharp Colors Partial Result Examples; do
  cp "$m.lean" "$build/"
  echo "Checking $m"
  (cd "$build" && "$LEAN" -o "$m.olean" "$m.lean") >>"$build/results" 2>&1 ||
    { cat "$build/results"; exit 1; }
done
cat "$build/results"
test "$(grep -c "^'Crease" "$build/results")" -eq 53
if grep -Ev "^'Crease.* (does not depend on any axioms|depends on axioms: \[propext, (Classical.choice, )?Quot.sound\])$" "$build/results"; then
  echo "Unexpected Lean diagnostic or dependency." >&2; exit 1
fi
echo "53 dependency reports passed in $build."
if [ "${1:-}" = "--proof" ]; then exit 0; fi
node controls/test.mjs
node controls/compare.mjs
python3 -E controls/parity.py
python3 -E controls/centroid.py
python3 -E controls/partial.py
python3 -E history/ruler.py
echo "Study 013 core controls passed."
