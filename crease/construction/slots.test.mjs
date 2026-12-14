import assert from 'node:assert/strict'
import {test} from 'node:test'
import {slotCount, slots} from './slots.mjs'

function exercise(m) {
  const cap=slotCount(m)
  const active=[0] // stack of exponents, indices are slot numbers minus one
  let pending=false, level=m, creations=0, distance=0, peak=1
  slots(m,{
    create(from,to,lo,hi) {
      assert.equal(pending,false)
      assert.equal(from,active.length)
      assert.equal(to,from+1)
      assert.equal(lo,active.at(-1))
      assert.ok(Number.isInteger(hi) && lo<hi && hi<=level-2)
      active.push(hi)
      peak=Math.max(peak,to)
      assert.ok(peak<=cap)
      creations++
      distance+=hi-lo
    },
    halve(slot,l) {
      assert.equal(pending,false)
      assert.equal(slot,active.length)
      assert.equal(l,level)
      assert.equal(active.at(-1),l-2)
      pending=true
      level--
    },
    drop(slot) {
      assert.equal(pending,true)
      assert.equal(slot,active.length)
      active.pop()
      pending=false
    }
  })
  assert.equal(level,1)
  assert.equal(pending,false)
  assert.equal(active.length,0)
  assert.equal(creations,m-2)
  assert.ok(distance<=5*(m-1))
  return {peak,distance}
}

test('reverse traversal uses a contiguous stack and linear doubling distance',()=>{
  for (let m=2; m<=1024; m++) exercise(m)
  for (const m of [1297,3127,100003]) exercise(m)
})

test('fifth-power boundaries and exact balanced cases',()=>{
  for (let b=1; b<=10; b++) {
    const m=b**5+1
    assert.equal(slotCount(m),1+5*(b-1))
    assert.equal(slotCount(m+1),1+5*b)
    assert.deepEqual(exercise(m),{peak:slotCount(m),distance:5*(b-1)*b**4})
    if (b>1) assert.equal(slotCount(m-1),slotCount(m))
  }
  for (const m of [1,-1,1.5,NaN,2**53]) assert.throws(()=>slotCount(m),RangeError)
})
