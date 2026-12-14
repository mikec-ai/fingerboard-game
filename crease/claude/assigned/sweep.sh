#!/bin/sh
# Work-count sweep. Deterministic. Output: out/sweep.jsonl (sorted).
cd "$(dirname "$0")"
node build_inst.mjs >/dev/null
FAMS="random equal alternating period4 paperfold paperflipMid paperflipThird paperNoise genfold toeplitzShift fibword thuemorse fibhinge blockSqrt blockQuart multiBlock nestedBlocks"
for s in dyadic sparse; do for f in $FAMS; do for lg in 10 11 12 13 14 15 16 17 18; do echo "$s $f $lg"; done; done; done |
  xargs -P 8 -L 1 node --max-old-space-size=16000 measure.mjs | sort > out/sweep.jsonl
wc -l out/sweep.jsonl
