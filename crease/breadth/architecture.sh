#!/bin/sh
# Reuse the checked Study 020 builder in isolation. Its dictionary theorem
# needs Mathlib. Supply --mathlib /path/to/mathlib4 at v4.19.0.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
src=$(dirname "$here")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work"/entropy/mathlib "$work"/reset "$work"/referee "$work"/credits "$work"/signals
cp "$src"/reset/*.lean "$work"/reset/
cp "$src"/referee/Mass.lean "$work"/referee/
cp "$src"/credits/*.lean "$src"/credits/verify.py "$work"/credits/
cp "$src"/entropy/*.lean "$src"/entropy/verify.py "$work"/entropy/
cp "$src"/entropy/mathlib/*.lean "$here"/Architecture.lean "$work"/entropy/mathlib/
packet=signals/AllPacket.lean
if [ -f "$src/$packet" ]; then
    cp "$src/$packet" "$work/$packet"
else
    git -C "$src" show "345f0e377b729ca39ffd2ac99aefe4f2331d1237:crease/$packet" > "$work/$packet"
fi
python3 -B "$work"/entropy/verify.py \
    --require Crease.Entropy.Breadth.dictionary_lower \
    --require Crease.Entropy.Breadth.covering_lower "$@"
