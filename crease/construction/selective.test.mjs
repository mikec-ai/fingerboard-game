import assert from 'node:assert/strict'
import test from 'node:test'
import { pleat } from './pleat.mjs'
import { replaySelective } from './selective.mjs'
import { replay } from './verify.mjs'

const turn = (h, left = true, sense = 'M') => ({ h, left, sense })
const packet = (h, left, sense, layers) => ({ h, left, sense, layers })

test('one exposed layer avoids bending the infinite continuation, on either face or side', () => {
  for (const left of [true, false]) for (const sense of ['M', 'V']) {
    const other = sense === 'M' ? 'V' : 'M'
    const first = turn(left ? 1 : 2, left, sense)
    const next = packet(left ? 2 : 1, !left, other, 1)
    const phases = [[first, next]]
    const original = structuredClone(phases)
    assert.deepEqual(replaySelective(2, phases), { word: left ? sense + other : other + sense, cost: 2 })
    assert.deepEqual(phases, original)
    assert.throws(() => replay(2, phases), /layer selector/)
    for (const bad of [turn(next.h, !left, other), { ...next, layers: 2 }, { ...next, sense }]) {
      assert.throws(() => replaySelective(2, [[first, bad]]), { code: 'EXTERIOR', phase: 1, turn: 2 })
    }
    assert.throws(() => replaySelective(2, [[first, { ...next, left }]]), { code: 'SIDE' })
  }
})

test('a locally exposed packet can still fail global motion checks', () => {
  const first = [turn(3), turn(5), packet(6, true, 'M', 1)]
  assert.throws(() => replaySelective(7, [first]), { code: 'TRAPPED', turn: 3 })
  const second = [turn(4), turn(6), packet(7, true, 'V', 3)]
  assert.throws(() => replaySelective(7, [second]), { code: 'COLOR', turn: 3 })
})

test('a whole-side hinge must clear old tips even with fresh crossings', () => {
  const phases = [[turn(3), turn(4), turn(5)]]
  const { trace } = replay(5, phases, { trace: true })
  assert.deepEqual(trace.at(-1).sites, [1, 5])
  assert.throws(() => replaySelective(5, phases), { code: 'BLOCKED', turn: 3 })
  const last = packet(5, true, 'M', 2)
  assert.throws(() => replaySelective(5, [[turn(3), turn(4), last]]), { code: 'BLOCKED' })
})

test('material identities in a four-layer crimp and sign persistence through resets', () => {
  const prefix = [turn(14), turn(18), turn(20, true, 'V')]
  const phase = [...prefix, packet(21, false, 'M', 4)]
  const { trace, word } = replaySelective(31, [phase, [], [turn(14, false, 'V')]], { trace: true })
  assert.deepEqual(trace.slice(0, 3), replay(31, [prefix], { trace: true }).trace)
  assert.deepEqual(trace[3].sites, [7, 13, 15, 21])
  assert.equal(trace[3].word[13], 'M')
  assert.equal(word, trace[3].word.slice(0, 13) + 'V' + trace[3].word.slice(14))
  assert.equal(trace[4].phase, 3)
})

test('invalid depths, off-strip hinges and cut ends fail closed', () => {
  for (const layers of [0, 1.5, undefined, -1, 2 ** 53]) {
    assert.throws(() => replaySelective(3, [[packet(1, true, 'M', layers)]]), TypeError)
  }
  assert.throws(() => replaySelective(3, [[packet(1, true, 'M', 2)]]), { code: 'DEPTH' })
  assert.throws(() => replaySelective(3, [[turn(-1_000_000)]]), { code: 'OUTSIDE' })
  assert.throws(() => replaySelective(3, [[turn(1)]], { finite: true }), TypeError)
})

test('pleat witnesses on both faces across dyadic boundaries', () => {
  const sizes = Array.from({ length: 257 }, (_, i) => i)
  const extended = process.env.PLEAT_LONG === '1'
  for (let m = 9; m <= (extended ? 13 : 10); m++) sizes.push(2 ** m - 1, 2 ** m, 2 ** m + 1)
  if (extended) sizes.push(16383)
  for (const n of sizes) for (const first of ['M', 'V']) {
    const phases = pleat(n, first)
    const result = replaySelective(n, phases)
    const pair = first === 'M' ? 'MV' : 'VM'
    assert.equal(result.word, pair.repeat(Math.ceil(n / 2)).slice(0, n))
    assert.equal(result.cost, phases.reduce((cost, phase) => cost + phase.length, 0))
  }
})
