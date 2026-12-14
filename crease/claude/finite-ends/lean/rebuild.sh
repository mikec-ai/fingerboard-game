#!/bin/sh
# Rebuild from clean: Potential.lean and Reset.lean (byte-identical copies of
# ../../proof-reset, checked by SHA-256), then
#   Finite.lean   finite strip, all layers, complete unfolds: per-turn alternation,
#                 the two phase inequalities, and cost >= m(m+1)/4 end to end
#   Reverse.lean  infinite line, all layers, reverse-unfold: cost >= m(m+1)/2 end to end
# Prints the axiom report and fails on any warning, error, forbidden token or extra axiom.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.elan/bin:$PATH"; export PATH
LEAN="${LEAN:-lean}"
rm -rf build; mkdir -p build
"$LEAN" --version
check() { got=$(shasum -a 256 "$1" | cut -d' ' -f1); [ "$got" = "$2" ] || { echo "$1 differs from the published SHA-256"; exit 1; }; echo "== $1 matches SHA-256 $2"; }
check Potential.lean 42070f2d6617e8be6037a3637702500df9ee16c39498b6dd03ad011961a64987
check Reset.lean 00b60245d6e68c27eabbc89e88f05856437d35bec19d1f811f2164c4bc025c5a
if grep -n -w -E 'sorry|axiom|admit|native_decide|unsafe|partial|implemented_by|opaque|extern|ofReduceBool' Finite.lean Reverse.lean; then
  echo "== FORBIDDEN TOKEN"; exit 1; fi
log=build/axioms.txt; : > "$log"
start=$(date +%s)
for f in Potential Reset Finite Reverse; do
  LEAN_PATH=build "$LEAN" -o "build/$f.olean" "$f.lean" 2>&1 | sed "s/^/[$f] /" | tee -a "$log"
  [ -f "build/$f.olean" ] || { echo "== $f failed to build"; exit 1; }
done
echo "== built 4 modules in $(( $(date +%s) - start )) s"
bad=$(grep -v -E "depends on axioms: \[propext(, Classical.choice)?, Quot.sound\]$|does not depend on any axioms$" "$log" || true)
if [ -n "$bad" ]; then echo "== UNEXPECTED OUTPUT (errors, warnings or extra axioms):"; echo "$bad"; exit 1; fi
echo "== $(grep -c -E '^\[(Finite|Reverse)\]' "$log") new theorems reported ($(wc -l < "$log" | tr -d ' ') in all); all within {propext, Classical.choice, Quot.sound}; no warnings, no errors"
