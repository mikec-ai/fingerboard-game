#!/bin/sh
# Entropy-referee: rerun everything.  sh run.sh [--quick]   (about 1 minute; Python 3.12 + numpy)
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
unset PYTHONOPTIMIZE || true
Q="${1:-}"
python3 -B t_sim.py          # simulator vs two independent referees (universal-referee/ref.py), both tip rules
python3 -B t_local.py        # local lemma: unit roll at many peaks, measured band, strict failure = the tips
python3 -B t_geom.py         # midpoint and binary setup lemmas at their stated hypotheses
python3 -B t_batch.py        # whole phases, every start column, every crease classified, planted violations
python3 -B t_pipeline.py $Q  # end-to-end sweep on biased / Markov / periodic words, last write wins
python3 -B t_xor.py $Q       # 0/4/11 XOR tile: exact marginals and entropy rate 2/3
python3 -B t_exact.py $Q     # exact E[F] under sources from the n <= 18 tables
python3 -B numerics.py       # price identity, stopping law, Markov sampling formula, strict tile
# Codex's own check embedded in the note under review (if the local copy is present)
NOTE="${SOURCE_RATE_NOTE:-/private/tmp/claude-501/s/471589488978/scratchpad/prog/source-rate.md}"
if [ -f "$NOTE" ]; then
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  python3 - "$NOTE" "$tmp/check.py" <<'PY'
import sys
s = open(sys.argv[1]).read(); a = s.index('```python') + 10; b = s.index('```', a)
open(sys.argv[2], 'w').write(s[a:b])
PY
  echo "Codex check.py from the note: $(python3 -B "$tmp/check.py")"
fi
echo "entropy-referee: all checks passed"
