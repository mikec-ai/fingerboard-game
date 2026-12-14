// Budgeted solver against the exhaustive table; plans replayed by Codex's independent oracle.
import { solve } from './solver.mjs'
import { buildTable, decode } from './table.mjs'
import { replay } from '../../mixed/oracle.mjs'
import { verify } from '../../review/oracle/vertex.mjs'
const T=buildTable(12); let cnt=0, replayed=0
for(let n=1;n<=12;n++) for(let c=0;c<3**n;c+=(n<11?1:7)){const w=decode(c,n)
  for(const o of [{pdb:0,relax:false},{pdb:0,relax:true},{pdb:8,relax:true},{pdb:0,relax:true,dominance:false}]){const r=solve(w,o); cnt++
    if(r.turns!==T[n][c]) throw Error(`BAD ${w} ${r.turns} ${T[n][c]} ${JSON.stringify(o)}`)
    if(c%97===0){const strip={gaps:Array(n+1).fill(1),signs:w}; replay(strip,{foldable:true,moves:r.moves}); verify(strip,r.moves); replayed++}}}
console.log(`solver agrees with table on ${cnt} (word, option) runs: all words n<=10, every 7th word n=11,12; ${replayed} plans replayed on two oracles`)
