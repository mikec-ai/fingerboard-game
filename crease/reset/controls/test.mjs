// node crease/reset/controls/test.mjs
// The old optimizers run as separate programs. The panel enumeration uses
// neither an optimizer's move generator nor any bound to discard cases.
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { candidates, exterior, flat, overwrite, turn } from './panels.mjs'

const here = new URL('.', import.meta.url)
const run = name => execFileSync(process.execPath, [fileURLToPath(new URL(name, here))], { encoding: 'utf8' })
const frozen = readFileSync(new URL('results.jsonl', here), 'utf8')
const data = frozen.trim().split('\n').map(JSON.parse)
assert.equal(data.length, 15)
assert.equal(run('check.mjs'), frozen)
assert.equal(run('forward.mjs'), data.slice(0, 12).map(r => [r.n, r.cost].join(' ') + '\n').join(''))

// The archived programs always fold left, recentering about the latest
// hinge. Recover absolute world coordinates before facing or parity tests.
const all = n => (1 << n) - 1
for (const { n, plan, cost } of data) {
  for (const alternating of [false, true]) {
    let old = { m: 0, v: 0 }, paid = 0
    for (const phase of plan) {
      let sheet = flat(n), h = 0
      for (const [distance, label] of phase) {
        h += distance
        const flip = alternating && h % 2 === 0
        const sense = (label === 'M') !== flip ? 1 : -1
        sheet = turn(sheet, h, true, sense)
        paid++
      }
      old = overwrite(old, sheet)
    }
    const m = alternating ? all(n) & 0x5555 : all(n)
    assert.deepEqual(old, { m, v: all(n) ^ m })
    assert.equal(paid, cost)
  }
}

// With finite ends the four-turn five-mark witness succeeds. On the
// infinite line the second fold would also write site 0. Mirror the test.
const first = turn(flat(5), 2, true, 1)
assert.deepEqual(exterior(first, 4), [0])
assert.throws(() => turn(first, 4, true, 1), /exterior/)
assert.deepEqual(exterior(turn(flat(5), 4, false, -1), 2), [6])
const finite = { finite: true }
const cut = turn(turn(first, 4, true, 1, finite), 5, true, 1, finite)
assert.equal(cut.v, 0b00100)
assert.deepEqual(overwrite(cut, turn(flat(5), 3, true, 1)), { m: 31, v: 0 })

// Site 3 is tangent at world hinge 5. Only sites 1 and 5 should write.
const two = turn(turn(flat(5), 3, true, 1), 4, true, 1)
assert.equal(two.x[2] + two.face[2], 2 * 5)
const three = turn(two, 5, true, -1)
assert.equal((two.m ^ three.m) | (two.v ^ three.v), 0b10001)
assert.equal(three.m & 4, 4)
assert.equal(overwrite(three, turn(flat(5), 3, true, -1)).m & 4, 0)

// Geometry.lean also permits moves that bend nothing. They are excluded
// from the exhaustive count. At h=0 we can leave the folded line alone
// or reflect it as a whole, negating all faces before the next turn.
const permissive = { allowIdle: true }
assert.deepEqual(turn(first, 0, true, -1, permissive), first)
const reflected = turn(first, 0, false, -1, permissive)
const direct = turn(first, 3, true, 1)
const mirrored = turn(reflected, -3, false, -1)
assert.equal(mirrored.m, direct.m)
assert.equal(mirrored.v, direct.v)
assert.deepEqual(mirrored.x, direct.x.map(x => -x))
assert.deepEqual(mirrored.face, direct.face.map(f => -f))

// Incomplete parity classes are unsafe. Scoring M at just sites 1 and
// 2 of a three-site line would remove two errors and leave none.
const incomplete = turn(turn(flat(3), 2, true, 1), 3, true, -1)
assert.equal(incomplete.m, 0b011)
assert.equal(incomplete.v, 0b100)

const size = new Uint8Array(1 << 15)
for (let i = 1; i < size.length; i++) size[i] = size[i >> 1] + (i & 1)
const weight = [0]
for (let i = 1; i <= 15; i++) {
  const band = Math.floor(Math.log2(i))
  weight.push(weight[i - 1] + (band + 1) / 2 ** band)
}

const counts = { phases: 0, exterior: 0, scores: 0, initialScores: 0, worse: 0, tight: 0 }

// All three choices at each joint are reachable by single-fold phases.
function incoming(n) {
  let states = [{ m: 0, v: 0 }]
  for (let j = 0; j < n; j++) {
    states = states.flatMap(({m, v}) => [{ m, v }, { m: m | (1 << j), v }, { m, v: v | (1 << j) }])
  }
  return states
}

function enumerate(n) {
  const starts = n <= 7 ? incoming(n) : []
  const full = all(n), odd = full & 0x5555, even = full ^ odd
  // Keep all eight labeled tests, even when some scores coincide at n=1.
  const goals = [[full, 0], [0, full], [odd, even], [even, odd],
                 [odd, 0], [0, odd], [even, 0], [0, even]]

  function score(phase, k) {
    counts.phases++
    assert.ok(size[phase.m | phase.v] <= 2 ** k - 1)
    for (const [m, v] of goals) {
      const good = size[(phase.m & m) | (phase.v & v)]
      const bad = size[(phase.m & v) | (phase.v & m)]
      assert.ok(Math.abs(good - bad) <= 1 && good <= 2 ** (k - 1))
      counts.scores++
      for (const old of starts) {
        const next = overwrite(old, phase)
        const before = size[(m & ~old.m) | (v & ~old.v)]
        const after = size[(m & ~next.m) | (v & ~next.v)]
        const d = before - after
        assert.ok(d <= good && bad <= after)
        assert.ok(d <= after + 1 && d <= 2 ** (k - 1))
        const drop = weight[before] - weight[after]
        assert.ok(drop <= k)
        counts.initialScores++
        if (after > before) counts.worse++
        if (drop === k) counts.tight++
      }
    }
  }

  function visit(sheet, k, center, origin, direction, reach) {
    const legal = []
    for (const h of candidates(sheet)) {
      if (exterior(sheet, h).length) {
        counts.exterior++
        continue
      }
      legal.push(h)
      for (const left of [true, false]) for (const sense of [1, -1]) {
        const next = turn(sheet, h, left, sense)
        const newM = next.m ^ sheet.m, newV = next.v ^ sheet.v
        for (let i = 1; i <= n; i++) {
          const bit = 1 << (i - 1)
          if (!((newM | newV) & bit)) continue
          assert.equal(i & 1, h & 1)
          if (k === 0) assert.equal(i, h)
          else {
            const twin = 2 * center - i
            assert.ok(twin >= 1 && twin <= n && twin !== i)
            assert.ok(((newM & bit) ? newV : newM) & (1 << (twin - 1)))
          }
        }
        score(next, k + 1)
        const remaining = k ? reach - Math.abs(h - origin) : Math.min(h - 1, n - h)
        visit(next, k + 1, k ? center : h, h, left ? 1 : -1, remaining)
      }
    }
    // Compare the entire set only after every panel-generated continuation.
    assert.equal(legal.length, reach)
    for (let d = 1; d <= reach; d++) assert.ok(legal.includes(origin + direction * d))
  }

  visit(flat(n), 0, 0, 0, 1, n)
}

// After a first hinge c, select a subset of the available radial distances
// as cumulative hinge travel. Each additional stop has four side/sense
// choices and omitting a stop contributes one option. Check both versions.
for (const { n, shapes } of data) {
  const start = counts.phases
  enumerate(n)
  let normal = 0, world = 0
  for (let c = 1; c <= n; c++) {
    const radius = Math.min(c - 1, n - c)
    normal += 2 ** radius
    world += 4 * 5 ** radius
  }
  assert.equal(shapes, normal)
  assert.equal(counts.phases - start, world)
}
assert.deepEqual(counts, {
  phases: 781216, exterior: 885728, scores: 6249728,
  initialScores: 14858880, worse: 1876272, tight: 114784,
})
console.log('Backward search 1–15, forward search 1–12, 30 independent witness replays passed.')
console.log('All moving sides and senses for effective folds, each nonempty prefix counted once.', counts)
