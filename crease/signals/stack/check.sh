#!/bin/sh
set -eu
cd "$(dirname "$0")"
unset PYTHONOPTIMIZE
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
python3 -B replay.py
python3 -B batch_check.py
python3 -B reuse_check.py
python3 -B plan-check.py --full > "$scratch/plan.csv"
diff -u plan.csv "$scratch/plan.csv"
python3 -B rotation.py > "$scratch/rotation.csv"
diff -u rotation.csv "$scratch/rotation.csv"
printf '%s\n' 'All 28 planner and nine signal rows match, including the frozen baseline and program digests.'
