import test from 'node:test'
import assert from 'node:assert/strict'
import { minimum, firstCosts, bestMaxOverlap } from './oracle.mjs'

test('only small assigned strips are admitted', () => {
  for (const run of [minimum, firstCosts, bestMaxOverlap]) {
    for (const bad of [null, ['M'], 3, '', 'MM?', 'mv', 'M ', 'M'.repeat(17)]) {
      assert.throws(() => run(bad), RangeError)
    }
  }
  assert.equal(minimum('M'.repeat(16)), 16)
})

test('an initially available hinge can strand a conflicting stack', () => {
  assert.deepEqual(firstCosts('M'), [1])
  assert.deepEqual(firstCosts('MMM'), [3, Infinity, 3])
  assert.deepEqual(firstCosts('MMV'), [3, 2, 3])
  assert.equal(minimum('MMVMMVV'), 3)
})

test('a largest fold can force a loss regardless of later tie breaks', () => {
  assert.deepEqual(firstCosts('MMMMVVM'), [4, Infinity, Infinity, Infinity, Infinity, 5, 5])
  assert.equal(bestMaxOverlap('MMMMVVM'), 5)
})

test('ties are free but the overlap constraint applies at every step', () => {
  // Both 2 and 7 are maximal. Only 7 attains the optimum.
  assert.deepEqual(firstCosts('MMVVMVMM'), [5, 5, Infinity, Infinity, Infinity, Infinity, 4, 5])
  assert.equal(bestMaxOverlap('MMVVMVMM'), 4)
  // Hinge 8 allows five folds only with a subsequent non-maximal fold.
  assert.equal(firstCosts('MMMMVVMMV')[7], 5)
  assert.equal(bestMaxOverlap('MMMMVVMMV'), 6)
})

test('study 002 through first failing length, checked by two traversals and symmetries', () => {
  const losses = []
  for (let n=1; n<=7; n++) {
    let worse = 0
    for (let bits=0; bits<2**n; bits++) {
      const pattern = Array.from({length:n}, (_,i) => bits & (1<<i) ? 'M' : 'V').join('')
      const optimal = minimum(pattern)
      const costs = firstCosts(pattern)
      assert.equal(optimal, Math.min(...costs), pattern)
      const reverse = [...pattern].reverse().join('')
      const invert = pattern.replace(/[MV]/g, c => c === 'M' ? 'V' : 'M')
      assert.deepEqual(firstCosts(reverse), [...costs].reverse(), pattern)
      assert.deepEqual(firstCosts(invert), costs, pattern)
      const greedy = bestMaxOverlap(pattern)
      assert.ok(greedy >= optimal && greedy <= n, pattern)
      if (greedy > optimal) worse++
    }
    losses.push(worse)
  }
  assert.deepEqual(losses, [0, 0, 0, 0, 0, 0, 8])
})
