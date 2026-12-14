#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
unset PYTHONOPTIMIZE
python3 -B crease/signals/cubic-obstruction.py
for name in cubic-cross cubic-wide cubic-audit; do
    node "crease/signals/$name.mjs"
done
