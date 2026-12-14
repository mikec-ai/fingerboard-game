// Compare ink words evaluated by Lean's own definitions (FibExport, run by lean.sh)
// with the referee simulator on the same turns.
import {readFileSync} from 'node:fs'
import {run} from './sim.mjs'
let cases=0,sites=0
for(const line of readFileSync(new URL('./out-lean-export.txt',import.meta.url),'utf8').trim().split('\n')){
  const [i,m,ns,word,...tags]=line.split(' '); const n=Number(ns)
  const phase=tags.map(t=>({h:Number(t.slice(2)),left:t[0]==='L',sense:t[1]}))
  const r=run(n,[phase])
  if(!r.ok)throw new Error(`Lean phase rejected: ${r.reason}`)
  let w=''; for(let x=1;x<=n;x++)w+='?MV'[r.ink[x]]
  if(w!==word)throw new Error(`ink differs at i=${i} m=${m}`)
  cases++; sites+=n
}
console.log(`Lean-evaluated ink equals referee simulator on ${cases} exported phases, ${sites} sites`)
