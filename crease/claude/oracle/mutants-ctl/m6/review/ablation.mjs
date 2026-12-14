import { shortestMixed } from './mixed.mjs'
import { replay } from '../mixed/oracle.mjs'
import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'

export function audit() {
  const frozen=readFileSync(new URL('./ablation.txt',import.meta.url))
  assert.equal(createHash('sha256').update(frozen).digest('hex'),
    '976a1adead5a8f6843d5735b087df1a403f5555bbae2372462af3e68fd4c4031')
  const modes={
    plain:{quotient:false,dominance:false,bound:'width'},
    parity:{dominance:false,bound:'width'},
    containment:{bound:'width'},
    walk:{bound:'span'},
    capacity:{bound:'capacity'}
  }
  let seed=0x011b00b5
  function draw() {
    seed^=seed<<13;seed^=seed>>>17;seed^=seed<<5
    return (seed>>>0)/2**32
  }
  const cases=[]
  for(const n of [10,14,18,22]) for(let i=0;i<10;i++){
    const signs=Array.from({length:n},()=>draw()<[.15,.55,.85][i%3]?'?':draw()<.5?'M':'V').join('')
    const strip={gaps:Array(n+1).fill(1),signs}
    const row={n,i,signs}
    for(const [label,options] of Object.entries(modes)){
      const a=shortestMixed(strip,options)
      replay(strip,{...a,foldable:true})
      row.turns??=a.turns
      assert.equal(a.turns,row.turns,signs)
      row[label]=a.stats.states
    }
    cases.push(row)
  }
  const totals=Object.fromEntries(Object.keys(modes).map(k=>[k,cases.reduce((a,b)=>a+b[k],0)]))
  return {cases,totals}
}

if(import.meta.main) console.log(JSON.stringify(audit(),null,2))
