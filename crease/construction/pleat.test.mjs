import assert from 'node:assert/strict'
import {test} from 'node:test'
import {pleat} from './pleat.mjs'

const opposite = s => s==='M' ? 'V' : 'M'

// A position check specific to two-turn crimps. Intersect two consecutive
// side tests to reconstruct exactly the panels untouched by the first
// hinge and moving at the second. This does not certify layer visibility.
// See selective.mjs for independent checks of the stack constraints.
function checkPositions(n,first) {
  const plan = pleat(n,first)
  const ink = Array(n+1)
  for (const phase of plan) {
    if (phase.length===1) {
      const {h,sense} = phase[0]
      assert.ok(h>=1 && h<=n)
      ink[h] = sense
      continue
    }
    const x = Array.from({length:n+2},(_,i)=>i)
    const moved = new Uint8Array(n+1)
    const written = new Uint8Array(n+1)
    for (const [j,{h,left,sense,layers}] of phase.entries()) {
      if (layers) {
        const prev = phase[j-1]
        assert.ok(!prev.layers && left!==prev.left && sense!==prev.sense)
        assert.equal(h-prev.h,prev.left?1:-1)
      }
      let hits=0
      for (let i=0; i<=n; ++i) {
        const onSide = left ? x[i]+x[i+1]<2*h : x[i]+x[i+1]>2*h
        moved[i] = Number(onSide && (!layers || !moved[i]))
        if (!i || moved[i]===moved[i-1]) continue
        assert.ok(x[i]===h && x[i-1]!==x[i+1] && !written[i])
        written[i] = 1
        ink[i] = x[i-1]<x[i] ? sense : opposite(sense)
        ++hits
      }
      if (layers) assert.equal(hits,layers)
      assert.ok(hits)
      for (let i=0; i<=n+1; ++i) {
        if (moved[Math.min(i,n)]) x[i]=2*h-x[i]
      }
    }
  }
  for (let i=1; i<=n; ++i) assert.equal(ink[i],i%2 ? first : opposite(first))
}

test('selective pleat signs and crimp positions',()=>{
  for (let n=0; n<=256; ++n) {
    checkPositions(n,'M')
    checkPositions(n,'V')
  }
  for (let m=9; m<=13; ++m) for (const d of [-1,0,1]) checkPositions(2**m+d,'M')
})

test('quadratic-in-log cost envelope, without materializing strips',()=>{
  for (let m=3; m<=50; ++m) for (const d of [-1,0,1]) {
    const n = 2**m+d
    if (n>2**50) continue
    const plan = pleat(n)
    const turns = plan.flat()
    const M = Math.floor(Math.log2(n))
    assert.ok(turns.length<=8*M*M)
    for (const {h,layers} of turns) {
      assert.ok(Number.isSafeInteger(h))
      if (layers) assert.ok(Number.isSafeInteger(layers)&&layers%2===0)
    }
  }
  for (const n of [-1,1.5,2**50+1]) assert.throws(()=>pleat(n),RangeError)
  assert.throws(()=>pleat(10,'X'),RangeError)
})
