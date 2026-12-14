import test from 'node:test'
import assert from 'node:assert/strict'
import { minimumPeak } from './load.ts'

test('load order follows actual turns, preserving width order, ties and exact sums', () => {
  const h = 1n << 512n
  const gaps = [3,1,1,2,2,1,1,3]
  const weights = [h,2,3,4,5,6,7]
  const signs = 'MM?VM??'
  const result = minimumPeak({gaps, signs}, weights)!
  assert.deepEqual(result.moves.map(m=>m.at), [4,6,7])
  assert.deepEqual(result.loads, [4n,8n,h+15n])
  assert.equal(result.peak, h+15n)
  assert.deepEqual(minimumPeak({gaps:gaps.map(g => h**BigInt(g)), signs}, weights), result)
  assert.equal(minimumPeak({gaps, signs:'MM?VV??'}, weights), null)
})

test('an empty route, zero weights, ties and impossible geometry', () => {
  assert.deepEqual(minimumPeak({gaps:[3], signs:''}, []), {loads:[],peak:0n,moves:[]})
  const strip = {gaps:[1,1,1,1], signs:'MMV'}
  assert.equal(minimumPeak(strip,[0,0,0])?.peak,0n)
  assert.equal(minimumPeak(strip,[1,5,1])?.peak,5n)
  assert.equal(minimumPeak({gaps:[2,1,2], signs:'??'},[1,1]),null)
})

test('malformed weights are rejected even on an infeasible input', () => {
  const strip = {gaps:[2,1,2], signs:'??'}
  for (const bad of [NaN, Infinity, -1, -2n, 0.5, Number.MAX_SAFE_INTEGER+1])
    assert.throws(() => minimumPeak(strip, [0,bad]), RangeError)
  assert.throws(() => minimumPeak(strip, [1]), RangeError)
  assert.throws(() => minimumPeak(strip, Array(2)), RangeError)
  assert.throws(() => minimumPeak({...strip, signs:'!?'},[1,1]), TypeError)
})
