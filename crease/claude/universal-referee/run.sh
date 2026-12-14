#!/bin/sh
# Referee checks of fold-compress (T2, L1, L2, L4, cups-and-caps, T5).  sh run.sh [--long]
# Needs python3 + numpy, node.  About 15 minutes (default); --long adds n = 2^20, 2^21 replays (~1 h).
set -e
cd "$(dirname "$0")"
mkdir -p data
echo "== referees agree; L1 exhaustive; L2 ==";            python3 test_replay.py
echo "== L4 stamp phases, turn bound, invariants, cups-and-caps =="; python3 test_stamp.py
echo "== T2: replays and mutation controls ==";            python3 test_t2.py $1; python3 test_mutations.py
echo "== lead's replays on the same programs ==";          python3 dump_programs.py data/progs.json && node lead_cross.mjs data/progs.json && rm -f data/progs.json
echo "== T2 cost recurrence, pure arithmetic ==";          python3 recurrence.py $1
echo "== T5 ==";                                           python3 test_t5.py $1
echo "== paper's Theorem 1 Step 0 and old tips ==";        python3 paper_tips.py
