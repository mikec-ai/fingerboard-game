// Studies 001–003. A failed assertion aborts the run before publishing a report.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { search } from './strip/search.ts'
import { largest, leftmostLargest } from './strip/policies.ts'
import { twoEnds } from './strip/two-ends.ts'
import { MODEL } from './strip/program.ts'
import { verify } from './strip/verify.ts'
import { minimum, bestMaxOverlap, firstCosts } from './oracle.mjs'

const digest = createHash('sha256')
const rows = []
const optima = new Map([['', 0]])
let discovery
for (let n = 1; n <= 12; n++) {
  const row = { n, cases: 2**n, greedyLoss: 0, largestLoss: 0, openingLoss: 0, checkedOpenings: 0 }
  const failures = []
  for (let bits = 0; bits < row.cases; bits++) {
    const s = bits.toString(2).padStart(n, '0').replaceAll('0','M').replaceAll('1','V')
    const checked = p => verify(s, p).moves.length
    const full = search(s)
    const optimum = checked(full.program())
    const greedy = checked(search(s, leftmostLargest).program())
    const constrained = checked(search(s, largest).program())
    const bothEnds = checked(twoEnds(s))
    assert.equal(optimum, minimum(s), s)
    assert.equal(bothEnds, optimum, s)
    assert.equal(constrained, bestMaxOverlap(s), s)
    assert.ok(optimum <= constrained && constrained <= greedy, s)
    for (const shorter of [s.slice(1), s.slice(0,-1)])
      assert.ok(optima.get(shorter) <= optimum, s)
    optima.set(s, optimum)

    // Check every forced opening including hinges that admit no completion.
    const forced = Array(n).fill(Infinity)
    for (const { at, cost } of full.openings) {
      forced[at-1] = checked(full.program(at))
      assert.equal(cost, forced[at-1], s)
    }
    assert.deepEqual(forced, firstCosts(s), s)
    row.checkedOpenings += n
    const biggest = full.openings.filter(c => c.overlap === full.openings[0].overlap)
    const opening = Math.min(...biggest.map(c => c.cost))
    assert.ok(optimum <= opening && opening <= constrained, s)
    row.greedyLoss += greedy > optimum
    row.openingLoss += opening > optimum
    if (constrained > optimum) {
      row.largestLoss++
      if (!discovery) failures.push({pattern: s, optimum, constrained, opening})
    }
    digest.update([s, greedy, constrained, optimum, bothEnds, ...forced].join(',') + '\n')
  }
  // Discovery ends after the first failing length. Later inputs are regressions.
  if (failures.length) discovery = { length: n, failures }
  rows.push(row)
}
const report = { model: MODEL, order: 'length ascending then M before V', rows, discovery,
  sha256: digest.digest('hex') }
if (process.argv.includes('--print')) console.log(JSON.stringify(report, null, 2))
else {
  assert.deepEqual(report, JSON.parse(readFileSync(new URL('studies.json', import.meta.url))), 'frozen census')
  console.table(rows)
  console.log('Verified', report.sha256)
}
