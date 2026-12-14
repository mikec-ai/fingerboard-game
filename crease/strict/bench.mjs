import {golden} from './golden.mjs'
import {auditWindows} from './window-audit.mjs'
import {packet} from '../transfer/packet.mjs'
import {upper} from './upper.mjs'
import {checkPattern} from '../transfer/periodic-audit.mjs'
import assert from 'node:assert/strict'
const cost=p=>p.reduce((s,q)=>s+q.length,0)
console.log('j,n,Packet,Coupled,cheaper,Fibonacci,phases,carriers,centers,stages')
for(const j of [5,8,10,14,20,30,50]){
  const N=2**j
  for(const n of [N-1,N,N+1,Math.floor(5*N/7)]){
    if(n>2**50)continue
    const a=packet(n),b=upper(n).phases
    for(const p of [a,b])assert.deepEqual(checkPattern(n,p,'M'),{ok:true})
    const r=auditWindows(n,golden(n))
    console.log([j,n,cost(a),cost(b),Math.min(cost(a),cost(b)),r.cost,r.phaseCount,r.carriers,r.centers,r.stages].join(','))
  }
}
