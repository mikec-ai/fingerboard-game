#!/bin/sh
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
sh ../construction/verify.sh --universal
node --test ../transfer/*.test.mjs ./*.test.mjs
python3 -B ../transfer/adjoint_test.py
python3 -B weighted_test.py
node weighted-pebble.mjs
node bench.mjs
if [ "${1:-}" = "--stress" ]; then
  node --max-old-space-size=2048 ../construction/grid-large.mjs 20 22 44 50
fi
