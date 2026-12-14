// Independent certificate check. The verifier reads only the paid turns,
// never the planner's periods, checkpoints, aliases or saved sites.
import { pathToFileURL } from 'node:url'

function odd(x) {
  while (x % 2 === 0) x /= 2
  return x
}

// Ascending chain of moduli W, 2W, 4W, ... . Each row of a level holds
// a union of intervals with that residue and step. Singletons go at the
// first modulus >= n. Endpoints always refer to original material.
function ledger(n, W) {
  const rows = new Map()
  let cap = W
  while (cap < n) cap *= 2
  for (let s = W; s <= cap; s *= 2) rows.set(s, new Map())

  function add(a, b, s) {
    const level = rows.get(s)
    let row = level.get(a % s)
    if (!row) { level.set(a % s, [a, b]); return }
    let j = 0
    while (j < row.length && row[j + 1] + s < a) j += 2
    const start = j
    while (j < row.length && row[j] <= b + s) {
      a = Math.min(a, row[j])
      b = Math.max(b, row[j + 1])
      j += 2
    }
    row.splice(start, j - start, a, b)
  }

  // Subtract all already-covered sites with coarser or equal step.
  // Then partition the gaps by the next binary digit. An ancestor
  // subtracted by the caller cannot cover any remaining child site.
  function need(a, b, s, ancestors = true) {
    let gaps = [a, b]
    for (let d = s; d >= (ancestors ? W : s); d /= 2) {
      const row = rows.get(d).get(a % d)
      if (!row) continue
      for (let j = 0; j < row.length; j += 2) {
        const lo = row[j], hi = row[j + 1]
        if (lo <= a && hi >= b) return
        const pending = []
        for (let i = 0; i < gaps.length; i += 2) {
          const x = gaps[i], y = gaps[i + 1]
          if (hi < x || lo > y) { pending.push(x, y); continue }
          if (x < lo) pending.push(x, x + Math.floor((lo - 1 - x) / s) * s)
          if (hi < y) pending.push(y - Math.floor((y - hi - 1) / s) * s, y)
        }
        if (!pending.length) return
        gaps = pending
      }
    }
    if (s >= cap) throw new Error('uncovered material ' + gaps[0])
    for (let i = 0; i < gaps.length; i += 2) {
      const x = gaps[i], y = gaps[i + 1], even = (y - x) % (2 * s) === 0
      need(x, even ? y : y - s, 2 * s, false)
      if (x < y) need(x + s, even ? y - s : y, 2 * s, false)
    }
  }

  return {
    write(a, b, step, correct) {
      if (a < 1 || b > n || b < a) throw new Error('exterior progression ' + a + '..' + b)
      const s = a === b ? cap : step
      if (!rows.has(s) || (b - a) % s) throw new Error('incompatible progression')
      if (correct) add(a, b, s)
      else need(a, b, s)
    },
    finish() {
      for (let a = 1; a <= Math.min(W, n); a++) need(a, n - (n - a) % W, W)
    },
  }
}

// A halving prefix followed by nondecreasing gaps. Identify the split
// directly from the transcript, with no phase metadata. A lone gap is
// an address from the initial fold.
function split(p, n) {
  let t = 0, previous = 0
  for (let i = 0; i < p.length; i++) {
    const { h, left, sense } = p[i]
    if (!Number.isSafeInteger(h) || h < 1 || h > n || left !== true ||
        !['M', 'V'].includes(sense) || 'layers' in p[i]) throw new Error('invalid turn')
    if (!i) continue
    const d = h - p[i - 1].h
    if (d <= 0) throw new Error('nonascending hinge')
    if (d < previous) t = i - 1
    previous = d
  }
  for (let i = 2; i <= t; i++) {
    if (2 * (p[i].h - p[i-1].h) !== p[i-1].h - p[i-2].h) throw new Error('non-dyadic setup')
  }
  if (t && p.at(-1).h - p[t].h >= p[t].h - p[t-1].h) throw new Error('address reaches prior tip')
  return t
}

export function auditGrid(n, phases, { first = 'M', pleat = false } = {}) {
  if (!Number.isSafeInteger(n) || n < 0 || n > 2**50 || !['M', 'V'].includes(first) ||
      typeof pleat !== 'boolean') throw new TypeError('invalid target')
  let W = 1, cost = 0, progressions = 0, writes = 0n
  const pivots = phases.map(p => {
    const t = split(p, n)
    if (t) W = odd(p[1].h - p[0].h)
    return t
  })
  const book = ledger(n, W)
  for (let k = phases.length - 1; k >= 0; k--) {
    const p = phases[k], t = pivots[k]
    if (!p.length) continue
    const origin = p[0].h
    for (let i = p.length - 1; i >= 0; i--) {
      const { h, sense } = p[i]
      const correct = (sense === first) !== (pleat && h % 2 === 0)
      cost++
      if (i === 0) {
        book.write(h, h, 0, correct)
        progressions++
        writes++
        continue
      }
      // Before setup turn i the map measures distance from equally
      // spaced centers created by i-1. Each center contributes two
      // crossings to an address strictly inside its cell. In a convex
      // suffix, inverting the last old address also gives a reflected
      // predecessor at or below the preceding hinge, never transverse.
      const u = Math.min(i - 1, t)
      const right = p[u].h, left = 2 * origin - right
      const d = h - right, step = u ? 2 * (right - p[u - 1].h) : 0
      book.write(left - d, right - d, step, !correct)
      book.write(left + d, right + d, step, correct)
      progressions += 2
      writes += 2n << BigInt(u)
    }
  }
  book.finish()
  return { n, cost, progressions, writes: String(writes), oddPeriod: W }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { grid } = await import('./grid.mjs')
  const { replay } = await import('./verify.mjs')
  const { default: assert } = await import('node:assert/strict')
  const turn = h => ({ h, left: true, sense: 'M' })
  const path = (...hs) => hs.map(turn)
  assert.throws(() => auditGrid(5, [path(2, 4)]), /exterior/)
  assert.throws(() => auditGrid(10, [path(5, 8, 10, 11)]), /invalid turn/)
  assert.throws(() => auditGrid(20, [path(10, 15, 18, 19)]), /non-dyadic/)
  assert.throws(() => auditGrid(20, [path(10, 14, 16, 18)]), /prior tip/)
  assert.throws(() => auditGrid(2**50, [path(1)]), /uncovered/)
  for (const n of [0, 31, 127, 257, 511, 1024]) {
    for (const first of ['M', 'V']) for (const pleat of [false, true]) {
      const goal = { first, pleat }
      const plan = grid(n, goal)
      const proof = auditGrid(n, plan, goal)
      const direct = replay(n, plan, { effective: true, trace: true })
      const alt = first === 'M' ? 'V' : 'M'
      const pair = first + (pleat ? alt : first)
      assert.equal(direct.word, pair.repeat(Math.ceil(n / 2)).slice(0, n))
      assert.equal(proof.cost, direct.cost)
      assert.equal(proof.writes, String(direct.trace.reduce((m, t) => m + t.sites.length, 0)))
      if (!n) continue
      const last = plan.at(-1).at(-1)
      last.sense = last.sense === 'M' ? 'V' : 'M'
      assert.throws(() => auditGrid(n, plan, goal), /uncovered/)
    }
  }
  console.log('Direct replay on 24 plans agreed, 20 final-sign corruptions rejected.')
  const wide = process.env.GRID_WIDE === '1'
  for (const n of wide ? [2**20 - 1] : [31, 65535, 2**24, 2**35 + 1, 2**50]) {
    const start = performance.now()
    const plan = grid(n, { wide })
    const built = performance.now()
    const proof = auditGrid(n, plan)
    const checked = performance.now()
    const longest = plan.reduce((m, p) => Math.max(m, p.length), 0)
    if (wide) assert.ok(longest > 1000)
    console.log(JSON.stringify({ ...proof, wide, phases: plan.length, longest,
      buildMs: Math.round(built - start), auditMs: Math.round(checked - built),
      peakKiB: process.resourceUsage().maxRSS }))
  }
}
