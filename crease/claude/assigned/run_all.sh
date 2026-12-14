#!/bin/sh
# One-command rerun of everything in this directory (about 15 minutes on 8+ cores; needs ~8 GB).
# Deterministic: fixed seeds; outputs are rewritten in out/. Compare with the committed copies.
set -e
cd "$(dirname "$0")"
node build_inst.mjs
node check_small.mjs 13 18 14          > out/check_small.txt      # references vs lab solvers, Lemma C
node check_theorems.mjs 14             > out/check_theorems.txt   # Theorem A, Lemmas 4-6
node check_extra.mjs 6 12              > out/check_extra.txt      # unequal widths, substrip index
node check_anchored.mjs exhaustive 20  > out/anchored_exhaustive.txt
node check_anchored.mjs mid 4000 2026  > out/anchored_mid.txt
node --max-old-space-size=16000 check_anchored.mjs large 18 > out/anchored_large.txt
node negatives.mjs                     > out/negatives.txt
node adversary.mjs 256 3000 11         > out/adversary.txt
./sweep.sh > out/sweep.log 2>&1 && node summarize.mjs > out/sweep_summary.txt
./sweep_anchored.sh > /dev/null
./bench.sh > /dev/null
tail -n 1 out/check_small.txt out/check_theorems.txt out/check_extra.txt out/anchored_exhaustive.txt out/anchored_mid.txt out/anchored_large.txt
cat out/sweep_summary.txt out/sweep_anchored_summary.txt out/bench_summary.txt
