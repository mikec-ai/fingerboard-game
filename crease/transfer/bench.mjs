import {rewind,price} from './rewind.mjs'
import {chunks} from './packet-chunks.mjs'
import {packet} from './packet.mjs'
import {pebble} from '../construction/pebble.mjs'
import {sweep} from '../construction/sweep.mjs'
import {rays} from '../construction/rays.mjs'
import {grid,scheduleGrid} from '../construction/grid.mjs'
import {auditGrid} from '../construction/grid.audit.mjs'
import * as binomial from './adjoint_binomial.mjs'
import {periodic,mixedPlan} from './periodic.mjs'
import {checkPattern} from './periodic-audit.mjs'
import {envelope} from './envelope.mjs'
import assert from 'node:assert/strict'

// Detect contact without assuming the template. Represent old world tips
// explicitly. One copy per occupied position suffices for a contact test.
function clears(plan) {
  for(const phase of plan){
    let old=new Set()
    for(const {h,left} of phase) {
      if(old.has(h))return false
      old=new Set([...old].map(x=>left?(x<h?2*h-x:x):(x>h?2*h-x:x)))
      old.add(h)
    }
  }
  return true
}
const cost=plan=>plan.reduce((s,p)=>s+p.length,0)
function full(n,plan,motif='M') {
  assert.deepEqual(checkPattern(n,plan,motif),{ok:true})
  return cost(plan)
}
console.log('j,best014clear,pebble,packet,ratio,chunks,grid,binomialGrid,MMVbinary,MMV,MMMV,partialRewind')
const ratios=[]
for(const j of [5,8,10,14,20,30,50]){
  const n=2**j-1
  const base=full(n,pebble(n)), improved=full(n,packet(n))
  const old=grid(n), retuned=scheduleGrid(n,binomial)
  for(const p of [old,retuned])assert.equal(auditGrid(n,p).cost,cost(p))
  assert.ok(cost(old)<=envelope(BigInt(j)).adaptive)
  // Frozen candidates include older paths that happen to be contact-free.
  const best=Math.min(n,base,...[old,sweep(n),rays(n)].filter(clears).map(cost))
  const m=full(n,mixedPlan(n,'MMV'),'MMV')
  const b=full(n,mixedPlan(n,'MMV',{binary:true}),'MMV')
  const one=full(n,periodic(n,'MMMV'),'MMMV')
  ratios.push(best/improved)
  console.log([j,best,base,improved,(best/improved).toFixed(4),cost(chunks(n)),cost(old),cost(retuned),b,m,one,price(rewind(n))].join(','))
}
console.error('median best014clear/packet',ratios.sort((a,b)=>a-b)[3].toFixed(4))
