#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
export PYTHONDONTWRITEBYTECODE=1
unset PYTHONOPTIMIZE
python3 crease/signals/check_crease.py
python3 crease/signals/capacity.py
node crease/signals/audit.mjs
python3 crease/signals/aperiodic.py
node crease/signals/diagonal.mjs
node crease/signals/windows.mjs
node crease/signals/challenger.mjs
node crease/signals/edge.mjs
