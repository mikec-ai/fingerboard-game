import test from 'node:test'
import assert from 'node:assert/strict'
import { MODEL } from '../strip/program.ts'
import { verify } from '../strip/verify.ts'
import { measureCapacity } from './capacity.mjs'

test('capped searches agree through ten bends and recover the first interval failure', () => {
  const result = measureCapacity()
  assert.deepEqual(result, {
    maxBends: 10, patterns: 2046, cases: 18434, disagreements: 0,
    firstDoubling: {pattern: 'MMV', cap: 1, before: 3, after: 2},
    witness: {
      pattern: 'MMMVVM', cap: 2, interval: [5,7], depth: 3,
      histories: [
        {hinges: [1,3,5], loads: [1,1,1], remaining: null},
        {hinges: [3,4,5], loads: [1,2,2], remaining: 1},
      ],
    },
  })

  // Check the discovered histories by independently replaying both complete
  // uncapped programs. Hinge 6 is the only possible final step from [5,7].
  const {pattern, cap, depth, interval, histories} = result.witness
  for (const {hinges, loads, remaining} of histories) {
    const moves = [...hinges, 6].map(at => ({at, left: true, sense: pattern[at-1]}))
    const {frames} = verify(pattern, {model: MODEL, pattern, moves})
    const {x} = frames[depth]
    assert.deepEqual([Math.min(...x), Math.max(...x)], interval)
    assert.deepEqual(frames.slice(1, depth+1).map(f => f.made.length), loads)
    assert.ok(Math.max(...loads) <= cap)
    assert.equal(frames.at(-1).made.length > cap ? null : 1, remaining)
  }
})
