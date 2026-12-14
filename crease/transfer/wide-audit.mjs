// Force the proved Grid parameters at scales with substantial sweeps.
// Do not import the 014 progression checker or trust the emitter's labels.
import assert from 'node:assert/strict'
import {grid} from '../construction/grid.mjs'
import {foldWrites} from './strides-fold.mjs'
import {envelope} from './envelope.mjs'
for(const a of [20,21,22]){
  const n=2**a-1, plan=grid(n,{wide:true})
  const signs=new Int8Array(n)
  let sweep=0, longest=0, turns=0, writes=0
  for(const phase of plan){
    turns+=phase.length
    if(phase.length>1000)sweep++
    longest=Math.max(longest,phase.length)
    for(const w of foldWrites([phase])){
      const x=Number(w.start), d=Number(w.step), q=Number(w.count)
      assert.ok(x>=0 && x+(q-1)*d<n)
      for(let i=0;i<q;i++)signs[x+i*d]=w.value
      writes+=q
    }
  }
  assert.equal(signs.findIndex(x=>x!==1),-1)
  assert.ok(turns<=envelope(BigInt(a)).wide && sweep>0)
  console.log(JSON.stringify({n,turns,writes,phases:plan.length,longerThan1000:sweep,longest}))
}
