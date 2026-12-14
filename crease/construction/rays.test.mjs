import assert from 'node:assert/strict'
import {test} from 'node:test'
import {rays} from './rays.mjs'
import {replay} from './verify.mjs'

const cost = plan => plan.reduce((s,p) => s+p.length, 0)
const ceiling = n => {
  // At j=1..m-2 there are 2j-1 offsets, each phase costs at
  // most m-j+2. At most two edge repairs per offset. Remaining
  // stencil contains at most 5 copies of 2m-3 marks.
  if (n < 8) return n
  const m = Math.floor(Math.log2(n))
  let limit = 5*(2*m-3)
  for (let j=1; j<=m-2; j++) limit += (2*j-1)*(m-j+4)
  return limit
}

function check(n, flip) {
  const plan = rays(n)
  assert.ok(cost(plan) <= ceiling(n))
  assert.equal(replay(n, plan, {effective:true}).word,'M'.repeat(n))
  if (flip) {
    // Integer reflection preserves parity. Flipping the world sense
    // on all even hinges converts a uniform program to a pleat.
    const pleat = plan.map(p => p.map(t => t.h%2 ? t : {...t,sense:'V'}))
    assert.equal(replay(n, pleat, {effective:true}).word,'MV'.repeat(Math.ceil(n/2)).slice(0,n))
  }
}

test('strict rays on arbitrary mark counts and power boundaries', () => {
  for (let n=0;n<=512;n++) check(n,true)
  for (let m=10;m<=14;m++) for (const d of [-1,0,1]) check(2**m+d,d===-1)
})

test('rays cost envelope and numerical range without allocating strips', () => {
  for (let m=4;m<=49;m++) {
    for (const d of [-1,0,1]) {
      const n=2**m+d, plan=rays(n)
      assert.ok(cost(plan)<=ceiling(n))
      assert.ok(plan.every(p=>p.every(t=>Number.isSafeInteger(t.h)&&t.h>=1&&t.h<=n)))
    }
  }
  assert.ok(cost(rays(2**50))<=ceiling(2**50))
  for(const n of [-1,1.5,2**50+1]) assert.throws(()=>rays(n),RangeError)
})
