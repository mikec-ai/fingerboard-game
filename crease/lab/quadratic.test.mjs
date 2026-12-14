import assert from 'node:assert/strict'
import test from 'node:test'
import { createHash } from 'node:crypto'
import { minimum } from '../oracle.mjs'
import { patternsThrough } from '../patterns.mjs'
import { MODEL } from '../strip/program.ts'
import { twoEnds } from '../strip/two-ends.ts'
import { verify as vertexReplay } from '../strip/verify.ts'
import { families, quadratic, verify } from './quadratic.mjs'

test('short optimal costs match vertex search and both witnesses replay', () => {
  for (const pattern of patternsThrough(12)) {
    const moves = quadratic(pattern)
    const studio = twoEnds(pattern).moves
    assert.equal(moves.length, studio.length, pattern)
    assert.equal(moves.length, minimum(pattern), pattern)
    assert.ok(verify(pattern, moves))
    assert.ok(verify(pattern, studio))
    vertexReplay(pattern, {model: MODEL, pattern, moves})
  }
})

test('world coordinates may reverse when a longer side moves', () => {
  const moves = [
    {at:1, left:false, sense:'M'},
    {at:0, left:true,  sense:'V'},
    {at:1, left:true,  sense:'V'},
  ]
  vertexReplay('MMV', {model: MODEL, pattern:'MMV', moves})
  assert.ok(verify('MMV', moves))
  assert.throws(() => verify('MMV', moves.with(1,{...moves[1], sense:'M'})), /sense/)
})

test('reject malformed or conflicting traces, incomplete programs and out-of-range words', () => {
  for (const bad of ['',null,[],['M'],'M?', 'mv','M\n']) {
    assert.throws(() => quadratic(bad))
    assert.throws(() => verify(bad,[]))
  }
  assert.throws(() => quadratic('M'.repeat(65536)), RangeError)
  const turn = {at:2,left:true,sense:'M'}
  assert.throws(() => verify('MMM',[turn]), /merged/)
  assert.throws(() => verify('MMV',[turn]), /Unfinished/)
  assert.throws(() => verify('MMV',[turn,turn]), /outside/)
  for (const bad of [null,{...turn,left:1},{...turn,at:2.1},{...turn,sense:'?'},{...turn,extra:0}])
    assert.throws(() => verify('MMV',[bad]), /Invalid/)
})

test('freeze prefix families across benchmark lengths', () => {
  const digest = createHash('sha256')
  let previous = families(1)
  for (let n=32; n<=16384; n*=2) {
    const inputs = families(n)
    for (const [name,word] of Object.entries(inputs)) {
      assert.equal(word.length,n)
      assert.ok(word.startsWith(previous[name]))
    }
    previous = inputs
    digest.update(JSON.stringify([n,inputs])+'\n')
  }
  assert.equal(digest.digest('hex'),'a7ec60bec60f55d928d0e3012987df29ae84767b678f3596e601e1461c8e3320')
})

test('long structured strips meet elementary lower bounds beyond the studio limit', () => {
  const n = 1023
  const {equal, alternating, paperfold} = families(n)
  for (const pattern of [equal, alternating, paperfold]) {
    const moves = quadratic(pattern)
    // Equal and alternating signs permit only end folds. Halving the
    // regular paperfold strip ten times reaches its doubling bound.
    assert.equal(moves.length, pattern === paperfold ? 10 : n)
    assert.ok(verify(pattern, moves))
  }
})
