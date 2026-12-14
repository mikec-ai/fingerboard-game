#!/bin/sh
cd "$(dirname "$0")"
FAMS="random equal alternating period4 paperfold paperflipMid paperflipThird paperNoise genfold toeplitzShift fibword thuemorse fibhinge blockSqrt blockQuart multiBlock nestedBlocks"
for f in $FAMS; do for lg in 10 11 12 13 14 15 16 17 18 19 20; do echo "$f $lg"; done; done |
  xargs -P 6 -L 1 node --max-old-space-size=16000 measure_anchored.mjs | sort > out/sweep_anchored.jsonl
node -e "
const rows=require('fs').readFileSync('out/sweep_anchored.jsonl','utf8').trim().split('\n').map(JSON.parse)
const g=Map.groupBy(rows,r=>r.fam)
const fit=p=>{const n=p.length,mx=p.reduce((a,q)=>a+q[0],0)/n,my=p.reduce((a,q)=>a+q[1],0)/n;return p.reduce((a,q)=>a+(q[0]-mx)*(q[1]-my),0)/p.reduce((a,q)=>a+(q[0]-mx)**2,0)}
console.log('family | exponent of work (lg 14..20) | work/(N lg N) at lg=12,16,20 | states/(N lg N) at 20 | max level states/N | T/(N*levels) | queries/state | turns')
for (const [f,v] of [...g].sort()) { v.sort((a,b)=>a.lg-b.lg); const at=l=>v.find(r=>r.lg==l); const L=v.at(-1)
 console.log(f.padEnd(15), fit(v.filter(r=>r.lg>=14).map(r=>[r.lg,Math.log2(r.work)])).toFixed(3), at(12).workPerNlog, at(16).workPerNlog, L.workPerNlog, '|', L.statesPerNlog, Math.max(...v.map(r=>r.maxLevelStatesPerN)), Math.max(...v.map(r=>r.TperNlevels)), L.queriesPerState, L.turns) }
" > out/sweep_anchored_summary.txt
cat out/sweep_anchored_summary.txt
