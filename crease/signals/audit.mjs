// Run with Node 24 and Python 3.10+ (standard libraries only).
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { runInNewContext } from 'node:vm'
import { replay } from '../construction/verify.mjs'
import { auditTips } from '../transfer/tips.mjs'

// Exercise the complete, trusted offline page script, including its first draw.
// These minimal document fields replace the screen, not the planner.
const html = readFileSync(new URL('./Crease-Signals.html', import.meta.url), 'utf8')
const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/gi)]
assert.equal(scripts.length, 1)
const fields = { which: {selectedIndex: 0}, rule: {checked: true}, cards: {}, restore: {}, result: {} }
const {solve, corr, graph} = runInNewContext(scripts[0][1] + '\n;({solve, corr, graph})',
  {document: {getElementById: id => fields[id]}}, {filename: 'Crease-Signals.html'})

// Ask the independent backward search for prices and signal data only.
// Keep the corpus in memory so a prior run cannot supply stale answers.
const cases = JSON.parse(execFileSync('python3', ['-B', '-c', `
import json
from itertools import product
from check_crease import corr, golay, optimum
words = {''.join(xs) for xs in product('MV', repeat=9)}
for n in (8, 10):
    words.update(w for pair in golay(n) for w in pair)
words.update(['VVMMVVMVMMMM', 'VVMVVMVVVMMM'])
print(json.dumps([[w, corr(w), optimum(w, False), optimum(w, True)] for w in sorted(words)]))
`], {cwd: import.meta.dirname, encoding: 'utf8'}))

const sizes = {8: 0, 9: 0, 10: 0, 12: 0}
// The page packs the geometry index and n mark bits into a 32-bit key.
for (const n of Object.keys(sizes).map(Number)) {
  for (const strict of [false, true]) assert.ok(graph(n, strict).length * 2 ** n <= 2 ** 32)
}
const mask = js => js.reduce((m, j) => m | (1 << (j - 1)), 0)
let checked = 0, frames = 0, contactPlans = 0, buriedPlans = 0
for (const [word, signal, carriedCost, strictCost] of cases) {
  const n = word.length
  sizes[n]++
  assert.deepEqual([...corr(word)], signal, word)
  for (const strict of [false, true]) {
    const id = word + (strict ? ' strict' : ' carried')
    const plan = solve(word, strict)
    assert.equal(plan.length, strict ? strictCost : carriedCost, id)
    const phases = []
    for (const {h, left, sense, reset} of plan) {
      if (reset) phases.push([])
      phases.at(-1).push({h, left, sense})
    }

    // Supply only actual world-space turns to both independent replays.
    const vertices = replay(n, phases, {trace: true, effective: true})
    const columns = auditTips(n, phases, {strict, visibility: 'whole'})
    for (const result of [vertices, columns]) {
      assert.equal(result.word, word, id)
      assert.equal(result.cost, plan.length, id)
    }
    // The page prints ink after each turn. A mistaken early write can be
    // invisible at the end, so compare every turn's sites and signs.
    for (const [i, {sites, word: ink}] of vertices.trace.entries()) {
      assert.equal(plan[i].touched, mask(sites), id)
      assert.equal(plan[i].m, mask(sites.filter(j => ink[j-1] === 'M')), id)
      frames++
    }
    if (columns.contactTurns) {
      contactPlans++
      assert.throws(() => auditTips(n, phases, {strict: true, visibility: 'whole'}), /old tip contact/)
    }
    if (columns.buriedTurns) buriedPlans++

    // Both 12-mark examples attain their carried optimum with all new
    // crossings exposed on the moving face. Use a strict witness for ties.
    if (n === 12 && strict === (carriedCost === strictCost)) {
      const visible = auditTips(n, phases, {visibility: 'swing'})
      assert.equal(visible.word, word)
      assert.equal(visible.cost, carriedCost)
    }

    // A final sign change keeps the geometry but must spoil the target.
    const last = phases.at(-1).at(-1)
    last.sense = last.sense === 'M' ? 'V' : 'M'
    assert.notEqual(replay(n, phases).word, word, id)
    assert.notEqual(auditTips(n, phases, {strict, visibility: 'whole'}).word, word, id)
    checked++
  }
}
assert.deepEqual(sizes, {8: 24, 9: 512, 10: 16, 12: 2})
assert.equal(checked, 1108)
assert.ok(contactPlans > 0 && buriedPlans > 0)
console.log({targets: sizes, checked, frames, contactPlans, buriedPlans})
