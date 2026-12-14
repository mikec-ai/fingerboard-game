import test from 'node:test'
import assert from 'node:assert/strict'
import { repair } from './repair.ts'

test('hard pins across indirect links conflict and clear independently', () => {
  const r = repair([3,1,1,2,2,1,1,3])
  r.set(1,0,null)
  r.set(3,0,null)
  assert.equal(r.optimum(), null)
  assert.equal(r.at(2), null)
  assert.equal(r.target(), null)
  const cause = r.conflict()
  assert.ok(cause?.kind === 'pins')
  assert.deepEqual(cause.marks.sort(), [1,3])
  r.set(5,null,0)
  r.set(3,0,0)
  assert.equal(r.optimum(), null)
  r.set(5,0,0)
  assert.equal(r.conflict(), null)
  assert.equal(r.at(3), 'V')
  assert.deepEqual(r.optimum(), {cost:0n, exponent:2})
})

test('a strong preference beats two weak votes, then ties exactly', () => {
  const h = 1n << 512n
  const r = repair([3n,1n,1n,2n,2n,1n,1n,3n].map(g => g*h))
  r.set(1,0,2n*h+1n)
  r.set(3,0,h)
  r.set(7,0,h)
  assert.deepEqual(r.optimum(), {cost:2n*h, exponent:2})
  assert.equal(r.at(1), 'M')
  assert.equal(r.at(3), 'V')
  assert.equal(r.at(7), 'V')
  r.set(1,0,2n*h)
  assert.deepEqual(r.optimum(), {cost:2n*h, exponent:3})
  assert.equal(r.at(1), '?')
  r.set(1,null,0)
  assert.equal(r.at(1), 'V')
  assert.deepEqual(r.optimum(), {cost:0n, exponent:2})
})

test('failure of geometry, empty input and rejected edits', () => {
  assert.deepEqual(repair([2,1,2]).conflict(), {kind:'geometry'})
  assert.equal(repair([1]).target(), '')
  const r = repair([1,1])
  for (const bad of [NaN,Infinity,-1,-1n,0.5,Number.MAX_SAFE_INTEGER+1])
    assert.throws(() => r.set(1,0,bad), RangeError)
  assert.throws(() => r.set(1,null,null), RangeError)
  assert.throws(() => r.set(0,0,0), RangeError)
  assert.throws(() => r.at(2), RangeError)
  assert.deepEqual(r.optimum(), {cost:0n, exponent:1})
})
