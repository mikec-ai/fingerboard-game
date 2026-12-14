#!/bin/sh
# Sharp-referee reproduction.  Python 3.12 + numpy; Lean 4.19.0 via ~/.elan (optional).
# Writes nothing outside this directory; Codex's sources are only read.
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
echo "### 1. Geometry: referee.md Section 1 setup, Section 3 phase, planted violations"; python3 -B t_geometry.py
echo "### 2. Two-colour lemma: component inequalities and brute force on small sets";      python3 -B t_fourier.py
echo "### 3. Price, integral, thresholds";                                               python3 -B numerics.py
echo "### 4. Lean 4.19.0: AllCost / AllCostMass (copies with #print axioms appended)"
if [ -x "$HOME/.elan/bin/lean" ]; then
  (cd lean && "$HOME/.elan/bin/lean" +leanprover/lean4:v4.19.0 AllCostAx.lean && "$HOME/.elan/bin/lean" +leanprover/lean4:v4.19.0 AllCostMassAx.lean)
else echo skipped; fi
