// Run with LEAN_PATH pointing to the directory containing Geometry.olean.
// The adapter evaluates the actual definitions. It makes no proof claims.
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'
import { candidates, exterior, flat, turn } from './panels.mjs'

const requests = [], expected = []
let sites = 0, illegal = 0

function compare(n, turns) {
  const line = [n]
  // Extend the observed range by one panel on each side. This lets the
  // finite panel implementation retain illegal ink outside the target.
  const pad = n + 2
  const width = n + 2 * pad - 1
  assert.ok(width <= 30, 'the adapter uses small integer masks')
  let sheet = flat(width)
  for (const [h, left, sense] of turns) {
    line.push(h, left ? 'L' : 'R', sense === 1 ? 'M' : 'V')
    sheet = turn(sheet, h + pad, left, sense, { finite: true, allowIdle: true })
  }
  const observations = []
  for (let i = 1; i <= width; i++) {
    const bit = 1 << (i - 1)
    const sign = sheet.m & bit ? 'M' : sheet.v & bit ? 'V' : '.'
    const pos = (sheet.x[i] - sheet.face[i]) / 2 - pad
    observations.push(String(pos) + sign)
    sites++
  }
  requests.push(line.join(' '))
  expected.push(observations.join(' '))
}

// Every effective history through seven sites, plus a forbidden last turn
// at each candidate hinge touching an exterior ray. No illegal recursion.
function visit(n, sheet, turns) {
  compare(n, turns)
  for (const h of candidates(sheet)) {
    if (exterior(sheet, h).length) {
      compare(n, [...turns, [h, true, 1]])
      illegal++
    } else {
      for (const left of [true, false]) for (const sense of [1, -1]) {
        visit(n, turn(sheet, h, left, sense), [...turns, [h, left, sense]])
      }
    }
  }
}

for (let n = 1; n <= 7; n++) visit(n, flat(n), [])
// Exterior zero, tangent at a hinge with active partners, idle move,
// whole-line reflection followed by a negative world hinge.
const first = [2, true, 1]
compare(5, [first, [4, true, 1]])
compare(5, [[3, true, 1], [4, true, 1], [5, true, -1]])
compare(5, [first, [2, true, 1]])
compare(5, [first, [0, false, 1], [-3, false, -1]])

const script = fileURLToPath(new URL('Observe.lean', import.meta.url))
const output = execFileSync(process.env.LEAN || 'lean', ['--run', script], {
  input: requests.join('\n') + '\n', encoding: 'utf8', maxBuffer: 8 * 1024 ** 2,
}).trimEnd().split('\n')
assert.equal(output.length, expected.length)
for (let i = 0; i < expected.length; i++) assert.equal(output[i], expected[i], requests[i])
assert.equal(illegal, 1280)
assert.equal(requests.length, 2523)
assert.equal(sites, 55137)
console.log('Lean and panel positions and signs agree.', { cases: requests.length, sites, enumeratedIllegal: illegal })
