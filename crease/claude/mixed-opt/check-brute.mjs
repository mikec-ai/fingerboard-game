import { buildTable, encode, decode } from './table.mjs'
import { plainOpt, bruteMixed, bruteMixedPhysical, allWords } from './lib.mjs'
const T=buildTable(10)
let c=0
for(let n=1;n<=9;n++) for(const w of allWords(n)){ const a=T[n][encode(w)]; const b=plainOpt(w); if(a!==b){console.log('MISMATCH',w,a,b);process.exit(1)}
  if(n<=8){const p=bruteMixed(w); if(p!==a){console.log('MISMATCH brute',w,a,p);process.exit(1)}}
  if(n<=7||(n===8&&c%7===0)){const p=bruteMixedPhysical(w); if(p!==a){console.log('MISMATCH phys',w,a,p);process.exit(1)}} c++}
console.log('table ok',c)
