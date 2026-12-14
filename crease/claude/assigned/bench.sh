#!/bin/sh
# Sequential wall-clock benchmark, one fresh process per cell. Output out/bench.jsonl
cd "$(dirname "$0")"
: > out/bench.jsonl
for lg in 14 16 18; do for f in random equal period4 fibword paperfold paperNoise fibhinge blockSqrt multiBlock; do
  for s in anchored sparse dyadic quadratic; do
    [ "$s" = quadratic ] && [ "$lg" -gt 14 ] && continue
    node --expose-gc --max-old-space-size=16000 bench.mjs $s $f $lg >> out/bench.jsonl
  done; done; done
node -e "
const rows=require('fs').readFileSync('out/bench.jsonl','utf8').trim().split('\n').map(JSON.parse)
const g=Map.groupBy(rows,r=>r.lg+' '+r.fam)
console.log('lg family turns | median ms: anchored sparse dyadic quadratic | fastest')
for (const [k,v] of g) { const m=Object.fromEntries(v.map(r=>[r.solver,r.medianMs])); if(new Set(v.map(r=>r.turns)).size!==1) throw Error('turn mismatch '+k)
 const best=Object.entries(m).sort((a,b)=>a[1]-b[1])[0][0]
 console.log(k.padEnd(16), String(v[0].turns).padStart(7),'|', ['anchored','sparse','dyadic','quadratic'].map(s=>String(m[s]??'-').padStart(9)).join(' '),'|',best) }
" > out/bench_summary.txt; cat out/bench_summary.txt
