import test from 'node:test'
import assert from 'node:assert/strict'
import { search } from '../strip/search.ts'
import { leftSizes, measureSpacing, tightPattern } from './spacing.mjs'

test('all viable left triples through 16 bends obey c >= a+b', () => {
  assert.deepEqual(measureSpacing(), {
    maxBends: 16, patterns: 131070, triples: 44952, equalities: 23496,
  })
})

test('the extremal family attains the Fibonacci bound throughout the A1 domain', () => {
  assert.equal(tightPattern(15), 'MMVVVMMVVVMMMVV')
  for (let n = 1; n <= 64; n++) {
    const pattern = tightPattern(n)
    assert.equal(pattern.length, n)
    const expected = [1,2,3,5,8,13,21].filter(h => 2*h-1 <= n)
    assert.deepEqual(leftSizes(pattern), expected, pattern)
  }
})

test('combining both directions agrees with all viable solver openings', () => {
  for (const pattern of ['M', 'MMMM', 'MMVVMVMM', 'MMMMVVM', tightPattern(15),
    tightPattern(41), tightPattern(64), 'MV'.repeat(32)]) {
    const end = pattern.length + 1
    const right = leftSizes([...pattern].reverse().join('')).map(h => end-h)
    // At a midpoint the same hinge is counted on both sides.
    const expected = new Set([...leftSizes(pattern), ...right])
    const actual = search(pattern).openings.map(o => o.at)
    assert.deepEqual(actual.sort((a,b) => a-b), [...expected].sort((a,b) => a-b), pattern)
  }
})
