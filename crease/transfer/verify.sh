#!/bin/sh
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
sh ../construction/verify.sh --transfer
node --test ./*.test.mjs
python3 -B adjoint_test.py
node bench.mjs
node envelope.mjs
