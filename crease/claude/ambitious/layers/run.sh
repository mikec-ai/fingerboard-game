#!/bin/sh
# Reproduces the computations of the K-capped folding study (crease/claude/ambitious/layers).
#   sh run.sh          a few minutes on an idle machine
#   sh run.sh --long   adds exhaustive tables to n = 16, the n = 100,000 replays, strict n = 1e5/1e6
# Needs cc, python3 + numpy, node.  Large program files go to a temp dir, not the repo.
set -e
cd "$(dirname "$0")"
LONG=""; [ "$1" = "--long" ] && LONG=1
echo "== 1. exhaustive K-capped tables (existing tables are reused; sh exact_all.sh N 8 --fresh recomputes) =="
sh exact_all.sh $([ -n "$LONG" ] && echo 16 || echo 13) ${THREADS:-8}
python3 analyze.py > data/analyze.out; tail -n 40 data/analyze.out
echo "== 2. kill tests: Lemma S, referee agreement, planted violations, bounds vs exhaustive data =="
python3 test_kill.py
echo "== 3. practical table (uniform, pleat, random), every program replayed by check.mjs with the cap =="
python3 practical.py $([ -n "$LONG" ] || echo --quick)
echo "== 4. strict rule =="
python3 strict_run.py $([ -n "$LONG" ] || echo --quick)
echo "== 5. arbitrary words: layer profile of the O(n/lg n) construction, majority heuristic =="
python3 allwords.py
echo "== 6. thickness: budgeted constructions and the single-phase exhaustive study =="
python3 thick.py $([ -n "$LONG" ] && echo 20000 || echo 4000)
cc -O2 -o phasecap phasecap.c && ./phasecap $([ -n "$LONG" ] && echo 24 || echo 16)
echo "ALL DONE"
