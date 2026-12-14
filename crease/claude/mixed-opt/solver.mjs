// Budgeted exact solver for mixed-sign UNIT strips (Claude, independent of
// Codex's shortestMixed except for importing its published lower bound so the
// comparison isolates the search changes).
//   1. state key = canonical word only (no interval offset; cost on a unit strip
//      is translation invariant), further quotiented by reversal;
//   2. iterative deepening with a per-state [lo,hi] memo: a state is never
//      solved more exactly than the caller's remaining budget requires;
//   3. lower bound = max(capacity bound, pattern database over all factors of
//      length <= K), the latter sound by the restriction lemma;
//   3b. the deep-recursion bound of relax.mjs (with pinned-run maximum);
//   4. same-end dominance as in the paper (re-implemented).
import { capacityBound } from '../../review/explore/span.mjs'
import { buildTable } from './table.mjs'
import { boundWithRuns } from './relax.mjs'
const flip = c => c === 'M' ? 'V' : c === 'V' ? 'M' : '?'
export function canon(s) {
  const a = [...s]
  for (let p = 0; p < 2; p++) {
    let first = -1, count = 0
    for (let i = p; i < a.length; i += 2) if (s[i] !== '?') { if (first < 0) first = i; count++; if (s[first] === 'V') a[i] = flip(s[i]) }
    if (count === 1) a[first] = '?'
  }
  return a.join('')
}
const rev = s => [...s].reverse().join('')
export function key(s) { const a = canon(s), b = canon(rev(s)); return a < b ? a : b }
function project(s, h, left) {
  const m = s.length, k = left ? h : m + 1 - h
  const out = left ? [...s.slice(h)] : [...s.slice(0, h - 1)]
  let added = 0
  for (let d = 1; d < k; d++) {
    const c = s[h - 1 + (left ? -d : d)]; if (c === '?') continue
    const j = left ? d - 1 : h - 1 - d
    if (out[j] === c) return null
    if (out[j] === '?') { out[j] = flip(c); added++ }
  }
  return { t: out.join(''), added }
}
function weaker(deep, shallow, left) {
  const shift = left ? shallow.length - deep.length : 0; let even = 0, odd = 0
  for (let i = 0; i < deep.length; i++) if (deep[i] !== '?') {
    const o = shallow[shift + i]; if (o === '?') return false
    const rel = deep[i] === o ? 1 : -1
    if (i % 2) { if (odd && odd !== rel) return false; odd = rel } else { if (even && even !== rel) return false; even = rel }
  }
  return true
}
let PDB = null, PDBK = 0
const code = { '?': 0, M: 1, V: 2 }
export function loadPDB(K) { if (PDBK !== K) { PDB = buildTable(K); PDBK = K } }
export function pdbBound(s) {
  const n = s.length; if (!PDB) return 0
  if (n <= PDBK) { let c = 0; for (let i = n - 1; i >= 0; i--) c = c * 3 + code[s[i]]; return PDB[n][c] }
  const K = PDBK, top = 3 ** (K - 1); let best = 0, c = 0
  for (let i = K - 1; i >= 0; i--) c = c * 3 + code[s[i]]
  best = PDB[K][c]
  for (let i = K; i < n; i++) { c = ((c / 3) | 0) + code[s[i]] * top; const v = PDB[K][c]; if (v > best) best = v }
  return best
}
export function solve(word, { pdb = 12, relax = true, dominance = true, cap = Infinity } = {}) {
  if (pdb) loadPDB(pdb)
  const stats = { states: 0, expansions: 0, rounds: 0 }
  const memo = new Map() // key -> {lo, hi, h, left}
  const lower = s => Math.max(capacityBound(s), pdb ? pdbBound(s) : 0, relax ? boundWithRuns(s) : 0)
  function get(s) {
    const k = key(s); let e = memo.get(k)
    if (!e) { e = s.length ? { lo: lower(s), hi: s.length } : { lo: 0, hi: 0 }; memo.set(k, e) }
    return e
  }
  // after search(s,b): either e.hi<=b and e.lo==e.hi (exact), or e.lo>b
  function search(s, b) {
    const e = get(s)
    if (e.lo > b || e.lo === e.hi) return e
    if (!e.seen) { e.seen = true; stats.states++ }
    stats.expansions++
    if (stats.expansions > cap) throw Error('cap')
    const m = s.length, W = m + 1
    const seen = [[], []], closed = [false, false]
    let minChild = Infinity
    outer: for (let k = W >> 1; k >= 1; k--) {
      for (let side = 0; side < 2; side++) {
        if (closed[side]) continue
        const left = side === 0, h = left ? k : W - k
        const c = project(s, h, left); if (!c) continue
        if (dominance) {
          if (!c.added) closed[side] = true
          if (seen[side].some(d => weaker(d, c.t, left))) continue
          seen[side].push(c.t)
        }
        const ce = get(c.t)
        if (ce.lo <= b - 1 && ce.lo !== ce.hi) search(c.t, b - 1)
        if (ce.lo < minChild) minChild = ce.lo
        if (ce.lo === ce.hi && 1 + ce.hi <= b) { // exact and within budget; b is >= e.lo so it is optimal iff it equals the proven lower bound
          if (1 + ce.hi < e.hi || e.h === undefined) { e.hi = Math.min(e.hi, 1 + ce.hi); e.h = h; e.left = left }
          if (e.hi === e.lo) break outer
        }
      }
      if (closed[0] && closed[1]) break
    }
    // every non-dominated child has cost > its lo-1...; children not solved exactly have lo > b-1
    if (e.lo !== e.hi) { const nl = Math.min(e.hi, 1 + minChild); if (nl > e.lo) e.lo = nl; if (e.lo > e.hi) e.lo = e.hi }
    return e
  }
  const root = get(word)
  let b = root.lo
  while (root.lo !== root.hi) { stats.rounds++; b = root.lo; search(word, b) }
  // replay moves
  const moves = []; let s = word, l = 0
  while (s.length) {
    const e = get(s); if (e.lo !== e.hi) search(s, e.hi)
    // stored (h,left) belongs to the key orbit; recover by trying both orientations
    let done = false
    const target = e.hi - 1
    for (let k = (s.length + 1) >> 1; k >= 1 && !done; k--) for (const left of [true, false]) {
      const h = left ? k : s.length + 1 - k, c = project(s, h, left); if (!c) continue
      const ce = get(c.t); if (ce.lo !== ce.hi) search(c.t, target)
      if (ce.lo === ce.hi && ce.hi === target) { moves.push({ at: l + h, left, sense: s[h - 1] === 'V' ? 'V' : 'M' }); if (left) l += h; s = c.t; done = true; break }
    }
    if (!done) throw Error('replay failed')
  }
  return { turns: root.hi, moves, stats }
}
