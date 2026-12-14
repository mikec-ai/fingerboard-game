// Independent coordinate implementation of the geometric greedy lemma.
// At each turn rebuild every candidate from scratch. A reflected point must
// exist for every interior mark, including marks on the stationary side.
// This checks the selection rule. It does not prove that the rule is sound.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { linear } from '../linear.ts'
import { ordinal } from '../ordinal.ts'
import { possible, replay } from '../oracle.mjs'

function coordinates({ gaps, signs }) {
  const x = [0]
  for (const gap of gaps) x.push(x.at(-1) + gap)
  const original = new Map(x.map((v, i) => [v, i]))
  const marks = new Map([...signs].map((s, i) => [x[i+1], s]))
  let start = 0, end = x.at(-1)
  const moves = []
  while (marks.size) {
    const nearest = v => Math.min(v - start, end - v)
    const hinges = [...marks.keys()].sort((a,b) => nearest(a) - nearest(b) || a - b)
    const h = hinges.find(v => hinges.every(w =>
      Math.abs(w - v) >= nearest(v) || marks.has(v + (v - w))))
    if (h === undefined) return { foldable: false, moves }
    const left = h - start <= end - h
    for (const [v, sign] of marks) {
      if (!(left ? v < h : v > h)) continue
      const to = h + (h - v)
      marks.delete(v)
      if (sign === '?') continue
      if (marks.get(to) === sign) return { foldable: false, moves }
      marks.set(to, sign === 'M' ? 'V' : 'M')
    }
    moves.push({ at: original.get(h), left, sense: marks.get(h) === 'V' ? 'V' : 'M' })
    marks.delete(h)
    if (left) start = h
    else end = h
  }
  return { foldable: true, moves }
}

const seed = 817223
let state = seed
const draw = k => (state = state * 16807 % 2147483647) % k
const random = n => ({
  gaps: Array.from({length: n+1}, () => draw(7)+1),
  signs: Array.from({length: n}, () => 'MV?'[draw(3)]).join(''),
})

// Grow a solvable strip by reversing legal turns. A copied packet may
// stop partway into the last stationary gap. Every copied sign inverts.
function planted(n) {
  let gaps = [100003], marks = []
  while (gaps.length <= n) {
    if (draw(2)) { gaps.reverse(); marks.reverse() }
    const k = 1 + draw(Math.min(gaps.length, n + 1 - gaps.length))
    const flap = gaps.slice(0,k).reverse()
    flap[0] = 1 + draw(flap[0])
    gaps = flap.concat(gaps)
    const mirror = marks.slice(0,k-1).reverse().map(c => c === 'M' ? 'V' : 'M')
    marks = [...mirror, 'MV'[draw(2)], ...marks]
  }
  return { gaps, signs: marks.map(c => draw(3) ? c : '?').join('') }
}

function* corpus() {
  for (let n = 7; n <= 14; n++)
    for (let j = 0; j < 128; j++) yield ['small', j % 2 ? random(n) : planted(n)]
  for (const n of [31, 127, 511, 1023]) {
    for (let j = 0; j < 16; j++) {
      yield ['random', random(n)]
      const strip = planted(n)
      yield ['planted', strip]
      const i = draw(n)
      const { signs, gaps } = strip
      const changed = signs.slice(0,i) + (signs[i] === 'M' ? 'V' : 'M') + signs.slice(i+1)
      yield ['edited', {gaps, signs: changed}]
      const changedGaps = [...gaps]
      changedGaps[draw(n+1)]++
      yield ['perturbed', { gaps: changedGaps, signs }]
      // The total remains safe, while doubling some coordinates would overflow.
      const factor = Number(BigInt(Number.MAX_SAFE_INTEGER) / BigInt(gaps.reduce((a,b) => a+b)))
      yield ['scaled', {gaps: gaps.map(g => g * factor), signs}]
    }
  }
}

const inputs = createHash('sha256'), traces = createHash('sha256')
const groups = {}
let beforeScaling
for (const [name, strip] of corpus()) {
  const row = groups[name] ??= {cases:0, foldable:0, maxBends:0}
  inputs.update(JSON.stringify([name, strip])+'\n')
  const answer = linear(strip)
  const id = name+'['+row.cases+']'
  assert.deepEqual(answer, coordinates(strip), id)
  if (name === 'small') assert.equal(answer.foldable, possible(strip), id)
  if (name === 'planted') {
    assert.ok(answer.foldable, id)
    beforeScaling = answer
  }
  if (name === 'scaled') assert.deepEqual(answer, beforeScaling, id)
  replay(strip, answer)

  // The order-only solver is free to choose a different route. Relabel each
  // gap by a strictly increasing function with a large additive constant.
  // This preserves comparisons while changing width ratios and total size.
  const other = ordinal(strip)
  assert.equal(other.foldable, answer.foldable, id)
  replay(strip, other)
  const wide = strip.gaps.map(g => 2n**160n + BigInt(g)**3n)
  assert.deepEqual(ordinal({ gaps:wide, signs:strip.signs }), other, id)
  traces.update(JSON.stringify(answer)+'\n')
  row.cases++
  row.foldable += Number(answer.foldable)
  row.maxBends = Math.max(row.maxBends, strip.signs.length)
}
const results = { seed, groups, inputs:inputs.digest('hex'), traces:traces.digest('hex') }
if (!process.argv.includes('--print'))
  assert.deepEqual(results,JSON.parse(readFileSync(new URL('stress.json', import.meta.url))))
console.log(JSON.stringify(results, null, 2))
