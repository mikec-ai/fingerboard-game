#!/bin/sh
# Use the same library as the entropy paper. Build only against pinned inputs.
set -eu
here=$(CDPATH='' cd "$(dirname "$0")" && pwd)
cd "${1:?Supply the path to a built Mathlib 4.19.0 checkout}"
test "$(git rev-parse HEAD)" = c44e0c8ee63ca166450922a373c7409c5d26b00b
git diff --quiet HEAD --
unset LEAN_PATH LEAN_SRC_PATH
lean --version | grep -F 'version 4.19.0,'
export LEAN_PATH="$(lake env printenv LEAN_PATH)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for module in Mask Gaps Face; do
  lean "$here/$module.lean" > "$tmp/$module" || { cat "$tmp/$module"; exit 1; }
  cat "$tmp/$module"
  if grep -E 'sorry|warning:|error:' "$tmp/$module"; then exit 1; fi
done
cat "$tmp/Mask" "$tmp/Gaps" "$tmp/Face" > "$tmp/all"
for name in Mask.oneClass Mask.twoClasses Mask.splitImpossible Mask.descent Triple.gap_criterion Triple.short_child Face.bridge; do
  grep -Fxq "'$name' depends on axioms: [propext, Classical.choice, Quot.sound]" "$tmp/all"
done
