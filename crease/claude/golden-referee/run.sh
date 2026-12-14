#!/bin/sh
# Reproduce the referee checks.  Reads Codex's tree (commit 7a16d17) read-only at
# /Users/collier/projects/fingerboard-game-codex/crease/strict ; writes only here.
# Quick set: ~10 min.  FULL=1 adds the n up to 2^28-1 replays and the Lean rebuild (~15 min more).
set -eu
cd "$(dirname "$0")"
node brute.mjs                                   | tee out-brute.txt          # simulator vs brute-force array model
node replay.mjs range 0 8000                     | tee out-replay-range-all4.txt   # every n, four targets
node replay.mjs range 8001 30000 M               | tee out-replay-range-M.txt
node replay.mjs list "$(node thresholds.mjs 4200000)" M > out-replay-thresholds.txt; tail -1 out-replay-thresholds.txt
node replay.mjs list '832039,832040,832041,3524577,3524579,2**22-1,2**22,2**22+1,5000001,7777777,9227464,9227466,2**24-1,2**24+1,31415926,2**25,2**26-1' M,VM | tee out-replay-large.txt
(node replay.mjs range 2300 4200 MMMV,MVVV; node replay.mjs range 3480 3620 MMMVMV,VVVMVM; node replay.mjs list '20011,65537,300007,2**21+5' MMMV,VVVMVM,MVMMMVMM) | tee out-replay-lift.txt
node stages.mjs 581 1023 4095 '2**14+3' 65536 '2**20-1' 3524579 '2**24+1' | tee out-stages.txt
node mutate.mjs                                  | tee out-mutate.txt
node mutate2.mjs                                 | tee out-mutate2.txt
python3 lemmas.py                                | tee out-lemmas.txt
python3 selftest.py                              | tee out-selftest.txt
python3 compare-wide.py                          | tee out-compare-wide.txt
python3 bound.py                                 | tee out-bound.txt
node cost.mjs                                    | tee out-cost.txt
if [ -n "${FULL:-}" ]; then
  node --max-old-space-size=8000 replay.mjs list '2**27+12345,2**28-1,102334155+1' M | tee out-replay-huge.txt
  ./lean.sh | tee out-lean-build.txt
fi
