#!/bin/sh
# Rebuild the anchored-recurrence development from scratch and print the axiom
# report. All build products stay inside this directory.
#   sh rebuild.sh            # Lean only
#   sh rebuild.sh --check    # also the Node transliteration check (check-defs.mjs)
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.elan/bin:$PATH"; export PATH
LEAN="${LEAN:-lean}"
rm -rf build upstream
mkdir -p build upstream
cp ../../proof/*.lean ../../proof/lean-toolchain upstream/
cp ../proof/Bridge.lean ../proof/Bounds.lean upstream/
cp upstream/lean-toolchain lean-toolchain
"$LEAN" --version

MINE="Anchored Radius Count"
echo "== forbidden tokens in the new files (expect no hits)"
for f in $MINE; do
  if grep -n -w -E 'sorry|axiom|admit|native_decide|unsafe|partial|implemented_by|opaque|extern|ofReduceBool' "$f.lean"; then
    echo "forbidden token in $f.lean"; exit 1; fi
done

log=build/axioms.txt; : > "$log"
build() { # dir module
  out=$(cd "$1" && LEAN_PATH="$OLDPWD/build" "$LEAN" -o "$OLDPWD/build/$2.olean" "$2.lean" 2>&1 | grep -v '^mask ' || true)
  [ -z "$out" ] || printf '%s\n' "$out" | sed "s/^/[$2] /" | tee -a "$log"
}
start=$(date +%s)
for f in Strip Model Hereditary Extreme Pick Reduction Decision Schedule Coarsening Peak Trim \
         Light Ordinal Bridge Bounds; do build upstream "$f"; done
for f in $MINE; do build . "$f"; done
echo "== built 15 prerequisite + 3 new modules in $(( $(date +%s) - start )) s"

bad=$(grep -v -E "(does not depend on any axioms|depends on axioms: \[propext(, Classical.choice)?, Quot.sound\])$" "$log" || true)
if [ -n "$bad" ]; then echo "== UNEXPECTED OUTPUT (errors, warnings or extra axioms):"; echo "$bad"; exit 1; fi
for f in $MINE; do [ -f "build/$f.olean" ] || { echo "== missing build/$f.olean"; exit 1; }; done
echo "== $(wc -l < "$log" | tr -d ' ') theorems reported; all within {propext, Classical.choice, Quot.sound}; no warnings, no errors"
echo "== new headline theorems:"
grep -E '^\[(Anchored|Radius|Count)\]' "$log"

if [ "${1:-}" = "--check" ]; then node check-defs.mjs; fi
