import test from 'node:test'
import assert from 'node:assert/strict'
import { baseline } from './baseline.ts'

test('already finished, unknown bend default and large exact distances', () => {
  assert.deepEqual(baseline({ gaps: [1], signs: '' }), { foldable: true, moves: [] })
  assert.deepEqual(baseline({ gaps: [2**52, 2**52-1], signs: '?' }), {
    foldable: true, moves: [{ at: 1, left: false, sense: 'M' }],
  })
  assert.throws(() => baseline({ gaps: [1, 0], signs: 'M' }))
})

test('choose by physical end distance even when the shorter turn spans more hinges', () => {
  // Left hinge 4 lies 10 units from its end. Right hinge 8 lies 11 units away.
  const result = baseline({ gaps: [4,3,2,1,1,2,3,12,11], signs: '????????' })
  assert.equal(result.foldable, true)
  assert.deepEqual(result.moves.map(m => m.at), [4,5,6,7,8])
  // Equal distances on opposite ends favor the left.
  const tie = baseline({ gaps: [2,1,1,4,3], signs: '????' })
  assert.deepEqual(tie.moves[0], { at: 2, left: true, sense: 'M' })
})

test('the turned edge may touch a hinge and leaves its assignment unconstrained', () => {
  const result = baseline({ gaps: [2,1,1,2,4], signs: 'MM?M' })
  assert.deepEqual(result, { foldable: true, moves: [
    { at: 2, left: true, sense: 'M' },
    { at: 3, left: true, sense: 'V' },
    { at: 4, left: true, sense: 'M' },
  ] })
})

test('midpoint turns left, and forced signs propagate from either side without editing input', () => {
  const target = Object.freeze({ gaps: Object.freeze([2,1,1,2]), signs: 'MM?' })
  assert.deepEqual(baseline(target), { foldable: true, moves: [
    { at: 2, left: true, sense: 'M' },
    { at: 3, left: true, sense: 'V' },
  ] })
  assert.deepEqual(baseline({ gaps: [3,1,1,2], signs: '?MM' }), { foldable: true, moves: [
    { at: 2, left: false, sense: 'M' },
    { at: 1, left: false, sense: 'V' },
  ] })
})

test('a geometric dead end or conflicting assignment preserves only the valid prefix', () => {
  assert.deepEqual(baseline({ gaps: [2,1,2], signs: '??' }), { foldable: false, moves: [] })
  assert.deepEqual(baseline({ gaps: [1,2,1,1,2], signs: '?M?M' }), {
    foldable: false, moves: [{ at: 1, left: true, sense: 'M' }],
  })
})

test('long outside gaps force a quadratic number of comparisons with linear trials', () => {
  for (const m of [1,2,5,100]) {
    const metrics = { trials: 0, comparisons: 0 }
    const result = baseline({ gaps: [2, ...Array(2*m-1).fill(1), 2], signs: '?'.repeat(2*m) }, metrics)
    assert.equal(result.foldable, false)
    assert.deepEqual(metrics, { trials: 2*m, comparisons: m*(m+1) })
  }
})
