#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
unset PYTHONOPTIMIZE
export PYTHONDONTWRITEBYTECODE=1
python3 -B crease/signals/hard-cross.py
python3 -B crease/signals/hard-review.py
python3 -B crease/signals/hard-check.py
python3 -B crease/signals/hard-sample.py
node crease/signals/hard-audit.mjs
node crease/signals/hard-pairs.mjs "$@"
