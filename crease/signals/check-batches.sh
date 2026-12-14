#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
unset PYTHONOPTIMIZE
python3 -B crease/signals/obstruction.py
for name in cross-batch batches-audit batches-wide trace; do
    node "crease/signals/$name.mjs"
done
