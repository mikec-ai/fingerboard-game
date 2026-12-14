#!/bin/sh
# Runs every check; needs python3 with numpy and scipy. About two minutes.
cd "$(dirname "$0")"
for f in t1_marginals t2_fourier1d t3_axis_decay t4_ball_lemma t5_parallelogram t6_triangle_product t7_robust_to_cells t8_spline_avoidance; do
  python3 -B $f.py || exit 1
done
