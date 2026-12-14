import assert from 'node:assert/strict'
import test from 'node:test'
import { linear } from './linear.ts'
import type { Strip } from './model.ts'
import { ordinal } from './ordinal.ts'

test('order-equivalent widths preserve the ordinal witness even when physical priorities switch', () => {
  const signs = '????'
  const a = { gaps: [3,1,1,5,5], signs }
  const b = { gaps: [4,2,2,5,5], signs }
  assert.equal(linear(a).moves[0].at, 2)
  assert.equal(linear(b).moves[0].at, 4)
  const answer = ordinal({ gaps: [2,1,1,3,3], signs })
  assert.ok(answer.foldable)
  assert.deepEqual(answer.moves.map(m => m.at), [2,3,4])
  assert.deepEqual(ordinal(a), answer)
  assert.deepEqual(ordinal(b), answer)
  // Every full or partial labeling sees the same comparisons.
  for (let i=0; i<81; i++) {
    const marks = i.toString(3).padStart(4,'0').replace(/[012]/g, d => 'MV?'[Number(d)])
    const p = ordinal({...a, signs: marks})
    assert.deepEqual(p, ordinal({...b, signs: marks}))
    assert.equal(p.foldable, linear({...b, signs: marks}).foldable)
  }
})

test('left sweep passes the surviving interval to the right and propagates either direction', () => {
  assert.deepEqual(ordinal({gaps:[1,4,2,1], signs:'M?V'}), {
    foldable: true, moves: [
      { at:1, left:true, sense:'M' },
      { at:3, left:false, sense:'V' },
      { at:2, left:false, sense:'M' },
    ],
  })
  assert.deepEqual(ordinal({gaps:[3,1,1,2], signs:'?MM'}).moves, [
    { at:2, left:false, sense:'M' }, { at:1, left:false, sense:'V' },
  ])
  const gaps = [1,2,2,1,1,2]
  assert.equal(ordinal({gaps,signs:'MM?MV'}).foldable, true)
  assert.deepEqual(ordinal({gaps,signs:'MMVMV'}), {
    foldable: false, moves: [{ at:1, left:true, sense:'M' }, { at:2, left:true, sense:'M' }],
  })
})

test('only individual widths need be representable, including beyond floating point range', () => {
  const h = 1n << 4096n
  assert.deepEqual(ordinal({gaps:[h],signs:''}), {foldable:true, moves:[]})
  assert.equal(ordinal({gaps:[h+1n,h,h+1n],signs:'??'}).foldable, false)
  const expected = ordinal({gaps:[2,1,1,2], signs:'MM?'})
  assert.deepEqual(ordinal({gaps:[h+1n,h,h,h+1n], signs:'MM?'}), expected)
  const m = Number.MAX_SAFE_INTEGER
  assert.deepEqual(ordinal({gaps:[m,m-1,m-1,m], signs:'MM?'}), expected)
})

test('invalid signs, gaps and mixed representations fail before comparison', () => {
  for (const gap of [0,0n,-1,-1n,NaN,Infinity,0.4,2**53,'1',undefined])
    assert.throws(() => ordinal({gaps:[gap], signs:''} as Strip))
  for (const input of [null, {gaps:[1,1n],signs:'V'}, {gaps:[],signs:''},
    {gaps:[1],signs:'?'}, {gaps:[1,1],signs:'X'}, {gaps:[1,1],signs:['M']}])
    assert.throws(() => ordinal(input as Strip))
})
