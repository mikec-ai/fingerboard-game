#!/bin/sh
# One-command rerun.  Usage: sh run.sh   (about 2.5 minutes; QUICK=1 for ~25 s, smaller bounds, overwrites results)
cd "$(dirname "$0")" && mkdir -p results
if [ -n "$QUICK" ]; then NB=12; NS=10; SIZES=40,56; HILL="16 20"; GAP=16,24; else NB=14; NS=11; SIZES=40,56,72,88; HILL="16 20 24 28 32"; GAP=16,24,32,40; fi
node check-brute.mjs        | tee results/check-brute.txt
node check-solver.mjs       | tee results/check-solver.txt
node audit6.mjs $NB $NS     | tee results/audit6.txt
node theorems.mjs $NB       | tee results/theorems.txt
node family.mjs             | tee results/family.txt
node bench.mjs $SIZES       | tee results/bench.txt
( for n in $HILL; do node hill.mjs $n codex 5; done; for n in $HILL; do node hill.mjs $n mine 5; done ) | tee results/hill.txt
node gap.mjs $GAP | tee results/gap.txt
node blocks.mjs | tee results/blocks.txt
