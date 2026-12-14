#!/bin/sh
# One-command rerun (about 8 minutes on 12+ cores).  LONG=1 adds the long runs (about 1.5 hours, 60 GB).
cd "$(dirname "$0")"
set -e
echo "== 1. symbolic checker vs explicit simulation, every n <= ${N:-600}, default and wide, plus mutations"
node crosscheck.mjs ${N:-600}
echo "== 2. explicit C simulation vs symbolic checker on forced-wide transcripts (n ~ 2^20..2^21) and mutations"
./direct-wide.sh
echo "== 3. symbolic verification of forced-wide transcripts"
node --max-old-space-size=16000 big.mjs wide 20 21 22 24 26 28 30 33
echo "== 4. symbolic verification of default transcripts"
GOALS=all node big.mjs default 20 30 40 50 n=1125899906842624
echo "== 5. abstract scheduler (exact turn counts, no transcript)"
python3 cost.py exact 20 21 22 24 26 | cut -c1-240
echo "== 6. proof-regime cost: sampled model and rigorous bound"
python3 cost.py huge
echo "== 7. tips at the hinge = tied gaps"
node tips.mjs 600
if [ "$LONG" = 1 ]; then
  node crosscheck.mjs 2000
  python3 cost.py table
  LONG=1 ./direct-wide.sh
  for a in 36 40; do node --max-old-space-size=90000 big.mjs wide $a; done
  for a in 44 47 50; do SHIM=1 node --max-old-space-size=100000 big.mjs wide $a; done
fi
