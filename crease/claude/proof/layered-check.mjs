// Finite sanity check of the DEFINITIONS in Bridge.lean (not of its proofs).
// `layeredMin` transliterates Layered.State / Bent / Legal / fold / Folds and
// is compared with Codex's independent programs. Deterministic, no randomness.
//   node layered-check.mjs
import assert from 'node:assert/strict'
import { minimum } from '../../oracle.mjs'
import { possible } from '../../mixed/oracle.mjs'
import { shortestAssigned } from '../../lab/assigned.mjs'
import { spanBound } from '../../review/explore/span.mjs'
import { shortestMixed } from '../../review/mixed.mjs'

// Minimum k with Folds m s 0 L flat k, or Infinity. '?' marks impose no sign.
export function layeredMin(gaps, signs, bothSides = false) {
  const L = gaps.reduce((a, b) => a + b, 0)
  const m = Array(L + 1).fill(null)
  let x = 0
  gaps.forEach((g, i) => { x += g; if (i < signs.length) m[x] = signs[i] })
  const bent = (f, u) => f[u - 1] === f[u + 1]
  const legal = (f, H) => {
    let fresh = false, sense = null
    for (let w = 1; w < L; w++) {
      if (f[w] !== H) continue
      if (m[w] === null) return false                      // Legal.rigid
      if (bent(f, w)) continue
      fresh = true                                          // Legal.fresh
      if (m[w] === '?') continue
      const need = (m[w] === 'M') !== (f[w + 1] < f[w])     // sense = s xor flipped
      if (sense !== null && sense !== need) return false    // Legal.signs
      sense = need
    }
    return fresh
  }
  const fold = (f, H, side) => f.map(v => (side ? v < H : H < v) ? 2 * H - v : v)
  const done = f => { for (let u = 1; u < L; u++) if (m[u] !== null && !bent(f, u)) return false; return true }
  let frontier = [Array.from({ length: L + 1 }, (_, u) => u)]
  const seen = new Set([frontier[0].join()])
  for (let depth = 0; frontier.length; depth++) {
    const next = []
    for (const f of frontier) {
      if (done(f)) return depth
      for (const H of new Set(f)) {
        if (!legal(f, H)) continue
        for (const side of bothSides ? [true, false] : [true]) {
          const g = fold(f, H, side), key = g.join()
          if (!seen.has(key)) { seen.add(key); next.push(g) }
        }
      }
    }
    frontier = next
  }
  return Infinity
}

function* words(alphabet, n) {
  if (!n) yield ''
  else for (const c of alphabet) for (const rest of words(alphabet, n - 1)) yield c + rest
}
const range = (s, offset) => {
  let h = 0, lo = 0, hi = 0
  for (let i = offset; i < s.length; i += 2) { h += s[i] === 'M' ? 1 : -1; lo = Math.min(lo, h); hi = Math.max(hi, h) }
  return hi - lo
}

// 1. Unit strips, fixed signs, 1..10 marks: optimum, halving, end folds, walk range.
let unit = 0, tightWalk = 0, endFold = 0
for (let n = 1; n <= 10; n++) for (const s of words('MV', n)) {
  const k = layeredMin(Array(n + 1).fill(1), s)
  assert.equal(k, minimum(s), s)
  assert.ok(n + 1 <= 2 ** k, s)                                         // Bounds.layered_halving
  let agree = true
  for (let i = 0; i + 2 < n; i++) agree &&= s[i] === s[i + 2]
  assert.equal(k === n, agree, s)                                       // Bounds.layered_end_folds
  const d = range(s, 0) + range(s, 1)
  assert.equal(d, spanBound(s), s)                                      // Within == span.mjs on fixed words
  assert.ok(d <= k, s)                                                  // Bounds.layered_walk_bound
  unit++; tightWalk += d === k; endFold += agree
}
console.log('unit fixed words', { words: unit, walkBoundTight: tightWalk, allEndFolds: endFold })

// 2. Either physical side gives the same optimum (Folds allows both).
let sides = 0
for (let n = 1; n <= 6; n++) for (const s of words('MV', n)) {
  assert.equal(layeredMin(Array(n + 1).fill(1), s, true), layeredMin(Array(n + 1).fill(1), s)); sides++
}
console.log('both-sides check', { words: sides })

// 3. Unequal widths 1..3, fixed signs, 1..5 marks: feasibility, optimum, restriction.
let uneven = 0, feasible = 0, cuts = 0
for (let n = 1; n <= 5; n++) for (const w of words('123', n + 1)) {
  const gaps = Array.from(w, Number)
  for (const s of words('MV', n)) {
    const k = layeredMin(gaps, s)
    assert.equal(Number.isFinite(k), possible({ gaps, signs: s }), w + s)
    const best = shortestAssigned({ gaps, signs: s })
    assert.equal(k, best ? best.moves.length : Infinity, w + s)
    uneven++
    if (!Number.isFinite(k)) continue
    feasible++
    for (let a = 0; a <= n; a++) for (let b = a + 1; b <= n + 1; b++) {     // Layered.restriction
      assert.ok(layeredMin(gaps.slice(a, b), s.slice(a, b - 1)) <= k, w + s); cuts++
    }
  }
}
console.log('uneven fixed strips', { strips: uneven, feasible, restrictions: cuts })

// 4. Unknown signs, widths 1..3, 1..4 marks: '?'-program == some completion == vertex oracle.
let mixed = 0, yes = 0
for (let n = 1; n <= 4; n++) for (const w of words('123', n + 1)) {
  const gaps = Array.from(w, Number)
  for (const s of words('MV?', n)) {
    const direct = layeredMin(gaps, s)
    let best = Infinity
    const free = [...s].flatMap((c, i) => c === '?' ? [i] : [])
    for (let bits = 0; bits < 2 ** free.length; bits++) {
      const t = [...s]; free.forEach((i, j) => { t[i] = bits >> j & 1 ? 'M' : 'V' })
      best = Math.min(best, layeredMin(gaps, t.join('')))
    }
    assert.equal(direct, best, w + s)                                    // '?' semantics == exists completion
    assert.equal(Number.isFinite(direct), possible({ gaps, signs: s }), w + s)
    mixed++; yes += Number.isFinite(direct)
  }
}
console.log('mixed strips', { strips: mixed, feasible: yes })

// 5. Unknown signs on unit strips, 1..8 marks: optimum vs Study 011 search and span bound.
let unknown = 0
for (let n = 1; n <= 8; n++) for (const s of words('MV?', n)) {
  const gaps = Array(n + 1).fill(1)
  const k = layeredMin(gaps, s)
  assert.ok(spanBound(s) <= k, s)
  const plan = shortestMixed({ gaps, signs: s })
  assert.equal(plan.moves.length, k, s)
  unknown++
}
console.log('unit mixed words', { words: unknown })
