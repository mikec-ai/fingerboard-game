import assert from 'node:assert/strict'
import test from 'node:test'
import { batch, canonical } from '../strip/shared.ts'
import { verify } from '../strip/verify.ts'
import { minimum } from '../oracle.mjs'
import { twoEnds } from '../strip/two-ends.ts'

// Observable signature: is the center fold viable after peeling down
// to each four-panel window? Mirror reflection reverses that bit string.
function signature(s) {
  const bits = [...s.slice(2)].map((c,i) => Number(c !== s[i]))
  return s.length + '/' + [bits.join(''),bits.reverse().join('')].sort()[0]
}

test('one decision per signature, matching independent shortest costs', () => {
  const solver = batch()
  const classes = new Map()
  for (let i = 2; i < 8192; i++) {
    const s = i.toString(2).slice(1).replaceAll('0','M').replaceAll('1','V')
    const label = signature(s)
    const { key } = canonical(s)
    if (classes.has(label)) assert.equal(classes.get(label), key)
    classes.set(label, key)
    const trace = verify(s, solver.solve(s))
    assert.equal(trace.moves.length, minimum(s), s)
  }
  assert.equal(classes.size, new Set(classes.values()).size)
  assert.equal(solver.size(), classes.size)
  assert.equal(solver.size(), 1087)
})

test('a cold cache reconstructs a full witness on both asymmetric and repeated strips', () => {
  for (const s of ['MMVVMVMM','MMMMVVM','MV'.repeat(32),'V'.repeat(64),'MMVVVMMVVVMMMVV']) {
    const solver = batch()
    const trace = verify(s, solver.solve(s))
    assert.equal(trace.moves.length, twoEnds(s).moves.length)
    const size = solver.size()
    const reversed = [...s].reverse().join('')
    verify(reversed, solver.solve(reversed))
    assert.equal(solver.size(), size)
  }
})

test('ablate both symmetries on the entire batch with the same recurrence', () => {
  const raw = batch(key => ({key, mirrored: false}))
  const parity = batch(s => ({
    key: [...s].map((c,i) => c === s[i%2] ? 'M' : 'V').join(''), mirrored: false
  }))
  const mirror = batch(s => {
    const reverse = [...s].reverse().join('')
    return {key: reverse < s ? reverse : s, mirrored: reverse < s}
  })
  const both = batch()
  for (let i = 2; i < 8192; i++) {
    const s = i.toString(2).slice(1).replaceAll('0','M').replaceAll('1','V')
    const costs = [raw, parity, mirror, both].map(b => verify(s,b.solve(s)).moves.length)
    assert.equal(new Set(costs).size, 1, s)
  }
  assert.deepEqual([raw, parity, mirror, both].map(b => b.size()), [8190,2048,4221,1087])
})
