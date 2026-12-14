#!/bin/sh
# Referee's reproduction script.  Python 3.12 + numpy; Lean 4.19.0 via ~/.elan (optional).
# Nothing here writes outside this directory.  Codex's source is only imported read-only.
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
echo "### 1. Codex's compiler replayed on the referee's simulator"; python3 -B t_codex.py
echo "### 2. Phase lemma (Sections 1-2), planted violations";        python3 -B t_packets.py
echo "### 3. Combinatorial lemmas (Sections 3-4)";                   python3 -B t_lemma.py
echo "### 4. Referee's re-implementation of the tex, scaled parameters, end to end"
python3 -B t_pipeline.py ${1:-}
[ "${1:-}" = long ] || echo "(run 'sh run.sh long' for the depth-5, n=24,000,000 case)"
echo "### 5. Finite-n arithmetic of the proved bound";                python3 -B bound.py
echo "### 6. Lean"
if [ -x "$HOME/.elan/bin/lean" ]; then (cd lean && "$HOME/.elan/bin/lean" +leanprover/lean4:v4.19.0 AllPacketAxioms.lean); else echo skipped; fi
