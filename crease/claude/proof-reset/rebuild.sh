#!/bin/sh
# Rebuild Potential.lean (Codex's arithmetic, byte-identical copy from 012/reset.md) and
# Reset.lean (the coordinate model and the end-to-end theorem) from clean, print the axiom
# report, and fail on any warning, error, forbidden token or unexpected axiom.
#   sh rebuild.sh           # Lean only, a few seconds
#   sh rebuild.sh --node    # also the Node transliteration (about 3 s more)
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.elan/bin:$PATH"; export PATH
LEAN="${LEAN:-lean}"
rm -rf build; mkdir -p build
"$LEAN" --version
want=42070f2d6617e8be6037a3637702500df9ee16c39498b6dd03ad011961a64987
got=$(shasum -a 256 Potential.lean | cut -d' ' -f1)
[ "$got" = "$want" ] || { echo "Potential.lean differs from the published SHA-256"; exit 1; }
echo "== Potential.lean matches SHA-256 $want"
if grep -n -w -E 'sorry|axiom|admit|native_decide|unsafe|partial|implemented_by|opaque|extern|ofReduceBool' Potential.lean Reset.lean \
   | grep -v -E 'Potential.lean:[0-9]+:(-- |theorem partial_band|#print axioms partial_band)|Potential.partial_band'; then
  echo "== FORBIDDEN TOKEN"; exit 1; fi
log=build/axioms.txt; : > "$log"
start=$(date +%s)
for f in Potential Reset; do
  LEAN_PATH=build "$LEAN" -o "build/$f.olean" "$f.lean" 2>&1 | sed "s/^/[$f] /" | tee -a "$log"
  [ -f "build/$f.olean" ] || { echo "== $f failed to build"; exit 1; }
done
echo "== built 2 modules in $(( $(date +%s) - start )) s"
bad=$(grep -v -E "depends on axioms: \[propext(, Classical.choice)?, Quot.sound\]$|does not depend on any axioms$" "$log" || true)
if [ -n "$bad" ]; then echo "== UNEXPECTED OUTPUT (errors, warnings or extra axioms):"; echo "$bad"; exit 1; fi
echo "== $(wc -l < "$log" | tr -d ' ') theorems reported; all within {propext, Classical.choice, Quot.sound}; no warnings, no errors"
if [ "${1:-}" = "--node" ]; then node reset-model.mjs 13; fi
