import assert from 'node:assert/strict'
import test from 'node:test'
import { patternsOfLength, patternsThrough } from './patterns.mjs'

test('the census is complete, ordered and free of duplicate inputs', () => {
  const counts = Array(13).fill(0)
  let previous = ''
  for (const s of patternsThrough(12)) {
    assert.match(s, /^[MV]{1,12}$/)
    assert.ok(s.length > previous.length || (s.length === previous.length && s > previous))
    counts[s.length]++
    previous = s
  }
  assert.deepEqual(counts.slice(1), Array.from({ length: 12 }, (_, i) => 2**(i+1)))
})

test('length filters preserve leading mountains and stream without materializing the corpus', () => {
  assert.deepEqual([...patternsOfLength(2)], ['MM', 'MV', 'VM', 'VV'])
  assert.equal(patternsOfLength(64).next().value, 'M'.repeat(64))
  for (const generate of [patternsOfLength, patternsThrough])
    for (const bad of [0, -1, 1.5, '2', 65])
      assert.throws(() => generate(bad).next(), RangeError)
})
