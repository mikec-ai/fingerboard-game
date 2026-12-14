#!/bin/sh
# dna-rows: bounds for the row-constrained two-strand DNA synthesis constant
#   c_q = lim E[T*(x,y)]/L   (Moav, Gabrys, Yaakobi, arXiv 2601.07968v2; binary: c_2 = 4 - 2*gamma).
#
#   ./run.sh          default run, about 15-20 minutes on 8 cores; writes out/run_default.txt
#   ./run.sh --long   additionally the heavy computations (hours, up to ~30 GB RAM); out/run_long.txt
#
# What each step is evidence for (R = rigorous certificate, X = exhaustive check, S = simulation):
#   ref.py, check_c_dp.py      X/S  the O(L^2) DP equals brute force and the paper's slot DP; binary identity
#   lf_sim.py                  S    slot-level simulation of the paper's LF and LF1 policies
#   mdp_exact.py               R    exact rational optimum of the w-window MDP, w <= 4; LF1 is optimal for w = 2
#   bin/mdp q w                R    integer certificate: upper bound on c_q from the optimal w-window policy,
#                                   and a lower bound valid for every w-window policy;  S: two-phase simulation
#   bin/exact q L              X    exact E[T*] over all q^(2L) pairs; superadditivity bound
#   bin/mc + mc_fit.py         S    Monte Carlo estimate of c_q with finite-size extrapolation
#   canon_check.py             X    brute-force validation of the canonical-window machinery
#   canon_drive.py / canon3    R    first-moment lower bound on c_q (directed rounding in the final pass)
#   bin/three, three_check.py  X/S  three strands per row
#   bin/layout                 S    layout freedom: random vs optimal pairing of strands into rows
# Seeds are fixed; reference output of the author's run is kept in out/ (files without the run_ prefix).
set -e
cd "$(dirname "$0")"; mkdir -p bin out
CC="${CC:-cc}"; NP="${NP:-8}"
for p in mc dpcheck exact mdp canon canon2 canon3 three layout; do $CC -O3 -march=native -o bin/$p src/$p.c -lm -lpthread; done
LONG=0; [ "$1" = "--long" ] && LONG=1
OUT=out/run_default.txt; : > $OUT
say(){ echo "$@" | tee -a $OUT; }
run(){ "$@" 2>/dev/null | tee -a $OUT; }
say "== 1. reproduce: DP vs brute force, policies"; run python3 src/ref.py; run python3 src/check_c_dp.py; run python3 src/lf_sim.py 2000 300
say "== 2. exact rational window-MDP optima (w<=4), LF and LF1 as exact Markov chains"; run python3 src/mdp_exact.py 4
say "== 3. numpy cross-check of the MDP, unequal windows"; run python3 src/mdp_asym.py
say "== 4. certified window-MDP bounds (upper bounds on c_q)"
for w in 1 2 3 4 5 6 7 8 9 10 11 12; do run ./bin/mdp 2 $w 5000 1e-9 $NP 0 0 30 0.9; done
for w in 1 2 3 4 5 6 7; do run ./bin/mdp 3 $w 5000 1e-9 $NP 0 0 30 0.9; done
for w in 1 2 3 4 5 6; do run ./bin/mdp 4 $w 5000 1e-9 $NP 0 0 30 0.9; done
say "== 4b. simulation of the two-phase policy built from the w=8 optimum (end effect ~ sqrt(L))"
run ./bin/mdp 2 8 5000 1e-10 $NP 2000 2000 30 0.9; run ./bin/mdp 2 8 5000 1e-10 $NP 50000 300 30 0.9
say "== 5. exact enumeration over all pairs"
for L in 2 4 6 8 10 12 14; do run ./bin/exact 2 $L $NP; done; run ./bin/exact 3 8 $NP; run ./bin/exact 4 6 $NP
say "   Monte Carlo at the same L (must agree with the exact E[T*] above within ~3 s.e.)"
for spec in "2 14" "3 8" "4 6"; do ./bin/mc $spec 400000 1 | awk '{m=$5/$3; printf "   MC q=%d L=%d: E[T*] = %.4f +- %.4f\n",$1,$2,m,sqrt(($6/$3-m*m)/$3)}' | tee -a $OUT; done
say "== 6. Monte Carlo and extrapolation"
rm -f out/run_mc.txt
src/run_mc.sh out/run_mc.txt $NP "2 100 2500 16" "2 300 1250 16" "2 1000 500 16" "2 3000 125 16" "2 10000 50 16" "3 100 2500 16" "3 300 1250 16" "3 1000 500 16" "3 3000 125 16" "3 10000 25 16" "4 100 2500 16" "4 300 1250 16" "4 1000 500 16" "4 3000 125 16" "4 10000 25 16"
run python3 src/mc_fit.py out/run_mc.txt 300
say "== 7. first-moment lower bounds from locally canonical interleavings"
run python3 src/canon_check.py
run ./bin/canon2 2 12 $NP 600 0.15 0.6
run python3 src/canon_drive.py 2 $NP "8:3 10:2 12:2 14:1 16:1 18:1" 0.19 1.27
run python3 src/canon_drive.py 3 $NP "6:3 8:2 10:2 11:1" 0.33 1.5 0.8
run python3 src/canon_drive.py 4 $NP "5:3 6:2 7:2 8:1 9:1" 0.42 1.5 0.55 0.75
say "== 8. LCS-type reductions (exhaustive, L=7)"; run python3 src/lcs_relation.py 7
say "== 9. three strands"; run python3 src/three_check.py 6
for L in 50 100 200; do run ./bin/three 2 $L $((20000/L)) 1; done
say "== 10. layout freedom"
for n in 4 8 16 20; do run ./bin/layout 2 100 $n 100 1; done; run ./bin/layout 2 400 16 50 1; run ./bin/layout 2 1600 16 20 1; run ./bin/layout 4 100 16 100 1
if [ $LONG = 1 ]; then
  OUT=out/run_long.txt; : > $OUT
  say "== L1. window MDP, large windows"; for w in 13 14 15; do run ./bin/mdp 2 $w 5000 1e-9 $NP 0 0 30 0.9; done
  run ./bin/mdp 3 8 5000 1e-9 $NP 0 0 30 0.9; run ./bin/mdp 3 9 5000 1e-9 $NP 0 0 30 0.9; run ./bin/mdp 4 7 5000 1e-9 $NP 0 0 30 0.9
  say "== L2. canonical windows, large n"
  run python3 src/canon_drive.py 2 $NP "14:1 16:1 18:1 20:0 22:0 24:0" 0.290 1.2164
  run python3 src/canon_drive.py 3 $NP "6:3 8:2 10:2 11:1 12:0 13:0 14:0" 0.33 1.5 0.8
  run python3 src/canon_drive.py 4 $NP "5:3 6:2 7:2 8:1 9:1 10:0 11:0" 0.42 1.5 0.55 0.75
  say "== L3. exact enumeration L=16, 18"; run ./bin/exact 2 16 $NP; run ./bin/exact 2 18 $NP
  say "== L4. Monte Carlo up to L=10^5"; rm -f out/run_mc_long.txt
  src/run_mc.sh out/run_mc_long.txt $NP "2 100 12500 16" "2 300 6250 16" "2 1000 2500 16" "2 3000 625 16" "2 10000 250 16" "2 30000 64 16" "2 100000 20 16" "3 100 12500 16" "3 300 6250 16" "3 1000 2500 16" "3 3000 625 16" "3 10000 250 16" "3 30000 64 16" "4 100 12500 16" "4 300 6250 16" "4 1000 2500 16" "4 3000 625 16" "4 10000 250 16" "4 30000 64 16"
  run python3 src/mc_fit.py out/run_mc_long.txt 300
  say "== L5. three strands, L=400"; run ./bin/three 2 400 100 1
fi
say "done."
