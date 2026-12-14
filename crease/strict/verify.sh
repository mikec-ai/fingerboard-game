#!/bin/sh
# Rebuild the proofs without cached .olean files, compare actual emitted
# turns with independent simulators and regenerate the numerical results.
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
sh ../construction/verify.sh --strict
node --test ../transfer/*.test.mjs ../universal/*.test.mjs ./*.test.mjs
node bench.mjs
