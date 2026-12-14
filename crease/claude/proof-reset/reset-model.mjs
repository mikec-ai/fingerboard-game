// Transliteration of the Lean definitions in Reset.lean (Turn, act, fold, Crossing, mark,
// Legal, LegalFrom, phase, run) with exact treatment of the two infinite rays.
//
// A shape p : Int -> Int is stored as its values on material points 0..n+1. Bends happen
// only at sites 1..n in a legal phase, so p is affine with slope +-1 on j <= 1 and on j >= n;
// `at` extends the window exactly, and `legal` quantifies over ALL integers j by solving
// for the unique candidate on each ray. No padding, no finite ends.
//
//   node reset-model.mjs [maxN=13]
//
// Checks, for every n: number of legal phases made of bending integer-hinge turns with the
// right side moving (the notes' "shapes"), optimum cost to all-M, and on every phase the
// pairing, capacity, write-once and odd-total properties. Then side checks (see bottom).
import assert from 'node:assert/strict'
const maxN = Number(process.argv[2] ?? 13)
const pop = m => { let k = 0; for (; m; m &= m - 1) k++; return k }

const at = (n, p, j) => j < 0 ? p[0] + (p[1] - p[0]) * j : j > n + 1 ? p[n + 1] + (p[n + 1] - p[n]) * (j - n - 1) : p[j]
const moves = (t, x) => t.right ? t.c < 2 * x : 2 * x < t.c
const act = (t, x) => moves(t, x) ? t.c - x : x
const fold = (p, t) => p.map(x => act(t, x))
const crossing = (n, p, c, j) => {
  const a = at(n, p, j - 1), x = at(n, p, j), b = at(n, p, j + 1)
  return 2 * x === c && ((a < x && x < b) || (b < x && x < a))
}
const mark = (n, p, t, j) => t.up === (at(n, p, j - 1) < at(n, p, j))
// Legal n p t: (forall j, Crossing p c j -> 1 <= j <= n) and (forall j, p j + p (j+1) != c)
function legal(n, p, t) {
  const c = t.c, sL = p[1] - p[0], sR = p[n + 1] - p[n]
  for (const j of [0, n + 1]) if (crossing(n, p, c, j)) return false
  if (c % 2 === 0) {                       // rays: p(j) = c/2 for some j < 0 or j > n+1 is a crossing
    if ((c / 2 - p[0]) * sL < 0) return false
    if ((c / 2 - p[n + 1]) * sR > 0) return false
  }
  for (let j = 0; j <= n; j++) if (p[j] + p[j + 1] === c) return false
  if ((c - 2 * p[0]) * sL <= -1 && Math.abs(c - 2 * p[0]) % 2 === 1) return false   // panel on left ray
  if ((c - 2 * p[n + 1]) * sR >= 1 && Math.abs(c - 2 * p[n + 1]) % 2 === 1) return false
  return true
}
const flat = n => Array.from({ length: n + 2 }, (_, j) => j)
const writes = (n, p, t) => {             // masks of sites written M and V by turn t (sense up=true)
  let M = 0, V = 0
  for (let j = 1; j <= n; j++) if (crossing(n, p, t.c, j)) { if (mark(n, p, t, j)) M |= 1 << (j - 1); else V |= 1 << (j - 1) }
  return [M, V]
}

// All phases whose every turn bends something. sides: which moving sides to enumerate.
function phasesOf(n, sides = [true], maxLen = Infinity) {
  const out = []
  ;(function grow(p, turns, bent) {
    if (turns.length >= maxLen) return
    const cs = new Set()
    for (let j = 1; j <= n; j++) if (crossing(n, p, 2 * p[j], j)) cs.add(2 * p[j])
    for (const c of cs) for (const right of sides) {
      const t = { c, right, up: true }
      if (!legal(n, p, t)) continue
      const [M, V] = writes(n, p, t)
      assert.ok(M | V)
      assert.equal(bent & (M | V), 0, 'site written twice in one phase')            // Lean: once
      assert.ok(pop(M | V) <= 2 ** turns.length, 'per-turn capacity')               // Lean: capacity_turn
      if (turns.length) assert.equal(pop(M), pop(V), 'later turns pair')            // Lean: turn_pairing
      const next = [...turns, { c, right, M, V }]
      out.push({ turns: next, bent: bent | M | V })
      grow(fold(p, t), next, bent | M | V)
    }
  })(flat(n), [], 0)
  return out
}

function optimum(n, phases) {
  const full = 2 ** n - 1, dist = new Float64Array(full + 1).fill(Infinity); dist[0] = 0
  const buckets = [[0]]
  for (let c = 0; c < buckets.length; c++) for (const m of buckets[c] ?? []) {
    if (dist[m] !== c) continue
    for (const { turns } of phases) {
      const k = turns.length
      for (let s = 0; s < 2 ** k; s++) {
        let nm = m
        turns.forEach((t, i) => { const up = s >> i & 1; nm = (nm | (up ? t.M : t.V)) & ~(up ? t.V : t.M) })
        if (c + k < dist[nm]) { dist[nm] = c + k; (buckets[c + k] ??= []).push(nm) }
      }
    }
  }
  return dist[full]
}

const expectPhases = [1, 2, 4, 6, 10, 14, 22, 30, 46, 62, 94, 126, 190]
const expectOpt = [1, 2, 3, 4, 5, 6, 6, 7, 8, 9, 9, 10, 10]
for (let n = 1; n <= maxN; n++) {
  const ph = phasesOf(n)
  let allWritten = 0
  for (const { turns, bent } of ph) {
    let M = 0, V = 0
    for (const t of turns) { M += pop(t.M); V += pop(t.V) }
    assert.ok(Math.abs(M - V) <= 1, 'pairing')                                       // Lean: pairing
    assert.ok(M + V <= 2 ** turns.length - 1, 'capacity')                            // Lean: capacity
    assert.equal((M + V) % 2, 1, 'a phase writes an odd number of sites')
    if (bent === 2 ** n - 1) allWritten++
  }
  const opt = optimum(n, ph)
  if (n <= expectPhases.length) { assert.equal(ph.length, expectPhases[n - 1]); assert.equal(opt, expectOpt[n - 1]) }
  console.log(JSON.stringify({ n, phases: ph.length, optimum: opt, phasesWritingEverySite: allWritten }))
}

// Side check 1: letting either side move changes no write pattern (only mirror images).
for (let n = 1; n <= Math.min(maxN, 9); n++) {
  const key = ph => ph.turns.map(t => t.M + ':' + t.V).join(',')
  const flip = ph => ph.turns.map(t => t.V + ':' + t.M).join(',')
  const a = new Set(phasesOf(n, [true]).map(key))
  const b = new Set(); for (const ph of phasesOf(n, [true, false])) { b.add(key(ph)); b.add(flip(ph)) }
  const a2 = new Set(a); for (const ph of phasesOf(n, [true])) a2.add(flip(ph))
  // identical up to exchanging the roles of M and V on a turn, which the free sense already provides
  const norm = s => new Set([...s].map(k => k.split(',').map(x => x.split(':').map(Number).sort((u, v) => u - v).join(':')).join(',')))
  assert.deepEqual([...norm(b)].sort(), [...norm(a2)].sort())
}
console.log('either-side check: same write patterns for n = 1..' + Math.min(maxN, 9))

// Side check 2: the full Lean turn set (any doubled hinge c in a window, including
// half-integer hinges and turns that bend nothing, either side) gives the same optimum.
function allPhases(n, maxLen) {
  const out = []
  ;(function grow(p, turns) {
    if (turns.length >= maxLen) return
    const lo = 2 * Math.min(...p) - 3, hi = 2 * Math.max(...p) + 3
    for (let c = lo; c <= hi; c++) for (const right of [true, false]) {
      const t = { c, right, up: true }
      if (!legal(n, p, t)) continue
      const [M, V] = writes(n, p, t)
      if (c % 2 !== 0) assert.equal(M | V, 0)
      const next = [...turns, { c, right, M, V }]
      out.push({ turns: next })
      grow(fold(p, t), next)
    }
  })(flat(n), [])
  return out
}
for (let n = 1; n <= Math.min(maxN, 5); n++) {
  const opt = optimum(n, allPhases(n, expectOpt[n - 1]))
  assert.equal(opt, expectOpt[n - 1])
}
console.log('full turn set (non-bending turns, half-integer hinges, either side): same optima for n = 1..' + Math.min(maxN, 5))

// Side check 3: the paper's Theorem 1, phase 1, read literally on the infinite line.
// n = 15 (k = 4): sites 1-3 M, 5-7 V, 9-11 M, 13-15 V after Step 0. Phase 1 folds at the
// middle of the MMM block nearest the centre (site 10) and then mountain-folds "at each
// place with label V or +", which includes the "+" at site 4. On the infinite line site 4
// is the twin of material point 16, which is not a site, so no legal phase that starts
// with a hinge at site 10 ever writes site 4.
{
  const n = 15
  const starts10 = phasesOf(n, [true, false]).filter(ph => ph.turns[0].c === 20)
  const hits = starts10.filter(ph => ph.bent & (1 << 3)).length
  assert.ok(starts10.length > 0); assert.equal(hits, 0)
  console.log(`paper Thm 1, k=4: of ${starts10.length} legal phases whose first hinge is site 10, the number that ever bend site 4:`, hits)
}
// Side check 4: the paper's Lemma 1 (all n creases in one go, end-free, all-layers) for n = 2.
{
  const every = phasesOf(2, [true, false]).filter(ph => ph.bent === 3).length
  assert.equal(every, 0)
  console.log('paper Lemma 1, n=2: no legal phase bends both sites on the infinite line:', every === 0)
}
