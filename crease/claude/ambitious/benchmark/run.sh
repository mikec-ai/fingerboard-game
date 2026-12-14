#!/bin/sh
# Fold-structure detectability benchmark.  usage: sh run.sh [--long] [--quick]
#   default : ~15-20 min on a quiet 16-core laptop (125 tasks x 4 strings; all local, synthetic, seeded)
#   --long  : adds n = 2^20 lattice families and the cube sweep on a 2^22 parent word (about 1 h more)
#   --quick : 7 tasks, ~1 min (smoke test)
# Needs python3 with numpy+scipy and a C compiler; zstd/brotli CLIs are used if present.
set -e
cd "$(dirname "$0")"
export OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 OPENBLAS_NUM_THREADS=1
mkdir -p out
python3 -B test_all.py | tee out/tests.log
python3 -B pair_lemma.py | tee out/pair_lemma.txt
python3 -B bench.py "$@" --out out/results.jsonl | tee out/bench.log
python3 -B summarize.py out/results.jsonl | tee out/summary.txt
case " $* " in *" --long "*) python3 -B scaling.py --long | tee out/scaling.txt;; *" --quick "*) ;; *) python3 -B scaling.py | tee out/scaling.txt;; esac
python3 -B emit_pairs.py --out out/pairs --family cube --params '{"k": 11}' --n 262143 --count 4 --seed 1
python3 -B emit_pairs.py --verify out/pairs
