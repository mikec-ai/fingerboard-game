// Optional independent replay on a particular reviewed file from Claude's
// branch. See 015/tips for the revision. No source from it is bundled.
// Widen serialization and sign masks in memory. Restrict enumeration to
// the desired turn for large cases. Do not change any legality tests.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { grid } from '../construction/grid.mjs'
import { auditTips } from './tips.mjs'

const src = readFileSync(process.argv[2], 'utf8')
assert.equal(createHash('sha256').update(src).digest('hex'),
  '205b6133a0eecd964a99a5b45d8b20caa422ba617c383455b794f28bafb366a6')
const wide = src.replace('65 + i', '256 + i').replace('charCodeAt(0) - 65', 'charCodeAt(0) - 256')
  .replace('let M = 0, V = 0', 'let M = 0n, V = 0n')
  .replaceAll('1 << (q - 1)', '1n << BigInt(q - 1)')
const focused = wide.replace('folds(key, mode)', 'folds(key, mode, wanted)')
  .replace('if (seenP.has(p))', 'if (p !== wanted.p || seenP.has(p))')
  .replace('sd of [1, -1]', 'sd of [wanted.sd]').replace('top of [true, false]', 'top of [wanted.top]')
const load = source => import('data:text/javascript;base64,' + Buffer.from(source).toString('base64'))
const all = await load(wide), one = await load(focused)

function check(n, makeSim, phases = grid(n)) {
  // Cell zero is held stationary in the external simulator. Account
  // for the world reflection exactly when that cell would have moved.
  const sim = makeSim(n), flat = sim.keyOf(sim.flat())
  const expected = auditTips(n, phases, { visibility: 'whole' })
  let count = 0, hits = 0, M = 0n, V = 0n
  for (const phase of phases) {
    let key = flat, sign = 1, base = 1
    for (const { h, left, sense } of phase) {
      const p = 1 + sign * (h - base), sd = (left ? -1 : 1) * sign
      const top = (sense === 'V') === (sign === 1)
      const moves = sim.folds(key, 'all', { p, sd, top })
        .filter(f => f.p === p && f.sd === sd && f.top === top)
      assert.equal(moves.length, 1)
      const move = moves[0]
      count++
      hits += move.cnt
      M = (M & ~move.V) | move.M
      V = (V & ~move.M) | move.V
      key = move.key
      if (sd === -1 && p >= 1) { sign = -sign; base = 2 * h - base }
    }
  }
  assert.equal(count, expected.cost)
  assert.equal(hits, expected.crossings)
  assert.equal(M & V, 0n)
  for (let i = 0; i < n; i++) {
    const bit = 1n << BigInt(i)
    assert.equal(M & bit ? 'M' : V & bit ? 'V' : '?', expected.word[i])
  }
  console.log({ n, count, hits, focused: makeSim === one.makeSim })
}
check(9, all.makeSim, [[5, 6, 8, 9].map(h => ({ h, left: true, sense: 'M' }))])
check(116, all.makeSim)
for (const n of [116, 1023, 4095]) check(n, one.makeSim)
