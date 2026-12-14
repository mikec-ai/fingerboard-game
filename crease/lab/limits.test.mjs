import assert from 'node:assert/strict'
import test from 'node:test'
import { limits } from './limits.mjs'
import { cutIndex } from './cuts.mjs'
import { families } from './quadratic.mjs'

// Check each direction without Manacher, bit operations, or a rank encoding.
function audit(strip) {
  const {gaps,signs}=strip
  const n=gaps.length
  const {left,right,radius}=limits(strip)
  for (let h=1; h<n; h++) {
    let a=0,b=0
    for (let k=1; h>=k && h+k<=n; k++) {
      if (k>1 && signs[h-k]===signs[h+k-2]) break
      const x=gaps[h-k], y=gaps[h+k-1]
      if (x<=y) a=k
      if (y<=x) b=k
      if (x!==y) break
    }
    assert.equal(left[h],a)
    assert.equal(right[h],b)
    assert.equal(radius[h],Math.max(a,b))
  }
}

test('opposite sign comparisons include the last bit of each word and skip the center',()=>{
  const p=2n**513n
  for (const n of [31,32,33,63,64,65,127,128,129]) {
    const m=2*n
    const base='M'.repeat(n)+'V'.repeat(n-1)
    for (let d=1; d<=n; d++) {
      const i=n+d-1
      const signs=d===n ? base : base.slice(0,i)+'M'+base.slice(i+1)
      const gaps=Array(m).fill(p)
      audit({gaps,signs})
      assert.equal(limits({gaps,signs}).radius[n],d)
      gaps[n-d]=p+1n
      audit({gaps,signs:base})
      audit({gaps:gaps.reverse(),signs:base})
    }
  }
  const gaps=Array(65536).fill(1)
  for (const signs of Object.values(families(gaps.length-1))) audit({gaps,signs})
})

test('a million panels with isolated valleys have a closed form for the count and obstructions',()=>{
  const n=1_000_000
  const gaps=Array.from({length:n},(_,i)=>2-(i%2))
  const cuts=cutIndex({gaps,signs:'M'.repeat(n-1)})
  // Every single and pair is possible, as are precisely the triples
  // starting with a 1. All longer intervals contain a 2,1,2.
  assert.equal(cuts.count,2_499_998n)
  assert.deepEqual(cuts.blocker(),{l:n-4,r:n-1})
  for (let i=0; i+3<=n; i+=2) {
    assert.equal(cuts.possible(i,i+3),false)
    assert.equal(cuts.possible(i+1,i+4),true)
  }
})
