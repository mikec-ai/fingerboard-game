#!/bin/sh
# Rebuild every Lean file (upstream copies + the four new ones) from scratch
# and print the axiom report. Build products stay inside this directory.
#   sh rebuild.sh            # Lean only, about 25 s
#   sh rebuild.sh --drivers  # also the upstream Node drivers and layered-check.mjs
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.elan/bin:$PATH"; export PATH
LEAN="${LEAN:-lean}"
rm -rf build upstream
mkdir -p build upstream
cp ../../proof/*.lean ../../proof/lean-toolchain upstream/
cp upstream/lean-toolchain lean-toolchain
"$LEAN" --version

echo "== forbidden tokens (expect only comment hits for 'partial')"
grep -n -w -E 'sorry|axiom|admit|native_decide|unsafe|partial|implemented_by|opaque|extern|ofReduceBool' \
  upstream/*.lean Bridge.lean Bounds.lean Transfer.lean GapBridge.lean || true

log=build/axioms.txt; : > "$log"
build() { # dir module
  out=$(cd "$1" && LEAN_PATH="$OLDPWD/build" "$LEAN" -o "$OLDPWD/build/$2.olean" "$2.lean" 2>&1 | grep -v '^mask ' || true)
  [ -z "$out" ] || printf '%s\n' "$out" | sed "s/^/[$2] /" | tee -a "$log"
}
start=$(date +%s)
for f in Strip Model Hereditary Extreme Pick Reduction Decision Schedule Coarsening Peak Trim \
         Light Ordinal Directed Frontier Visibility Scan Gap Index; do build upstream "$f"; done
for f in Bridge Bounds Transfer GapBridge; do build . "$f"; done
echo "== built 19 upstream + 4 new modules in $(( $(date +%s) - start )) s"

bad=$(grep -v -E "(does not depend on any axioms|depends on axioms: \[propext(, Classical.choice)?, Quot.sound\])$" "$log" || true)
if [ -n "$bad" ]; then echo "== UNEXPECTED OUTPUT (errors, warnings or extra axioms):"; echo "$bad"; exit 1; fi
echo "== $(wc -l < "$log" | tr -d ' ') theorems reported; all within {propext, Classical.choice, Quot.sound}; no warnings, no errors"

if [ "${1:-}" = "--drivers" ]; then
  mkdir -p tmp; TMPDIR="$PWD/tmp"; export TMPDIR
  node layered-check.mjs
  (cd ../../proof && node check.mjs | tail -1 && node check-mixed.mjs | tail -1 && node check-decision.mjs | tail -3)
  rm -rf tmp
fi
