import test from 'node:test'
import assert from 'node:assert/strict'
import { MODEL } from './strip/program.ts'
import { search } from './strip/search.ts'
import { largest, leftmostLargest } from './strip/policies.ts'
import { verify } from './strip/verify.ts'
import { twoEnds } from './strip/two-ends.ts'

test('check a standalone program without relying on its producer', () => {
  const strip = 'MMMMVVM'
  const program = JSON.parse(JSON.stringify(search(strip).program()))
  const trace = verify(strip, program)
  assert.deepEqual(trace.frames.map(f => f.made), [[], [1], [4], [2,6], [3,5,7]])
  assert.equal(trace.moves.length, 4)
  program.moves[0].at = 0
  assert.equal(trace.moves[0].at, 1)
  assert.throws(() => verify(strip, program), /hinge/)
  // Reflecting the whole result by turning the other side is also legal.
  verify('MM', { model: MODEL, pattern: 'MM', moves: [
    { at: 1, left: false, sense: 'M' }, { at: 0, left: true, sense: 'V' }
  ] })
})

test('replay rejects wrong instance, malformed input, wrong signs and incomplete goals', () => {
  const p = search('MM').program()
  const [one, two] = p.moves
  for (const bad of [null, [], { ...p, model: 'other' }, { ...p, pattern: 'VV' },
    { ...p, cost: 1 }, { ...p, moves: {} }, { ...p, moves: [one, two, two] },
    { ...p, moves: [one] }, { ...p, moves: [null] }])
    assert.throws(() => verify('MM', bad))
  for (const patch of [{ at: '1' }, { left: 1 }, { at: 1.5 }, { sense: 'V' },
    { sense: '?' }, { moves: [] }, { at: Infinity }, { at: 0 }])
    assert.throws(() => verify('MM', { ...p, moves: [{ ...one, ...patch }, two] }))
  for (const s of ['', 'M?', 'M\n', 'M'.repeat(65)]) {
    assert.throws(() => search(s))
    assert.throws(() => twoEnds(s))
  }
})

test('changing only the tie policy changes the answer', () => {
  const strip = 'MMVVMVMM'
  const solve = search(strip, largest)
  assert.deepEqual(solve.openings.map(c => c.at), [2, 7])
  assert.equal(solve.program().moves.length, 4)
  assert.equal(search(strip, leftmostLargest).program().moves.length, 5)
  assert.equal(search(strip, choices => choices.slice(-1)).program().moves.length, 8)
  assert.throws(() => solve.program(1))
  assert.throws(() => search(strip, () => []))
})

test('both end pivots must be kept, including distinct hinges tied on overlap', () => {
  for (const s of ['MMMMVVM', 'MMVVMVMM', 'MMMMVVMMV']) {
    for (const p of [s, [...s].reverse().join('')]) {
      const plan = verify(p, twoEnds(p))
      assert.equal(plan.moves.length, search(p).program().moves.length)
    }
  }
})

test('longer cases include uniform, periodic, recursively mirrored and seeded inputs', () => {
  let seed = 815
  let mirrored = 'M'
  while (mirrored.length < 63)
    mirrored += 'V' + [...mirrored].reverse().map(c => c === 'M' ? 'V' : 'M').join('')
  const inputs = ['M'.repeat(64), 'MV'.repeat(32), mirrored, 'MMVV'.repeat(16)]
  for (let n = 13; n <= 64; n++) {
    inputs.push(Array.from({ length: n }, () =>
      (seed = seed * 16807 % 2147483647) % 2 ? 'M' : 'V').join(''))
  }
  for (const p of inputs) {
    const a = verify(p, search(p).program())
    const b = verify(p, twoEnds(p))
    assert.equal(a.moves.length, b.moves.length, p)
    assert.ok(b.moves.length >= Math.ceil(Math.log2(p.length + 1)))
  }
})

test('changing all even bends preserves a plan after flipping even world senses', () => {
  for (const s of ['MMMMMMM', 'MMMMVVM', 'MMVVVMMVVVMMMVV']) {
    const swap = (c: string) => c === 'M' ? 'V' : 'M'
    const p = twoEnds(s)
    const pattern = [...s].map((v,i) => i%2 ? swap(v) : v).join('')
    const moves = p.moves.map(m => m.at%2 ? m : { ...m, sense: swap(m.sense) })
    verify(pattern, { ...p, pattern, moves })
    assert.equal(twoEnds(pattern).moves.length, moves.length)
  }
})
