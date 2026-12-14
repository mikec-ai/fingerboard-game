// Symbolic checker for whole-side fold transcripts under the rules of
// crease/claude/proof-reset/Reset.lean (LegalPhase / phase / run).
// Written from the Lean definitions; shares no code with Codex's verify.mjs or grid.audit.mjs.
//
// A phase is a list of {h, left, sense}.  From the flat state, turn i maps world positions by
//   left : p -> h + |p - h|      right : p -> h - |p - h|.
// Material point s is a Crossing at the next hinge H iff p(s) = H and s has never been at an
// earlier hinge of the phase (then its two neighbours are still on opposite sides); a point that
// has been at an earlier hinge has coincident neighbours for the rest of the phase (a tip).
// So the crossings at H are obtained by pulling {H} back through the earlier turns: the preimage
// of x under a turn at h is {x, 2h - x} if x is strictly on the image side, nothing otherwise
// (x = h is a tip and is dropped).  The slope of p along the material flips on the mirrored
// branch.  Sets are kept as signed arithmetic progressions, so periodic packets stay O(1) size.
//
// Final signs: phases are processed last to first with a set C of sites already written by later
// phases.  A wrong write outside C is a wrong final sign; at the end C must be all of 1..n.
// This is exact (no appeal to the structure of the construction).

const NativeSet = globalThis.Set
const SAFE = 2 ** 52
const chk = x => { if (!(Math.abs(x) <= SAFE)) throw new Error('unsupported: number too large'); return x }
export class Unsupported extends Error {}

function coalesce(list, cap) {
  if (list.length < 2) return list
  list.sort((a, b) => a[3] - b[3] || a[0] - b[0])
  const out = [list[0]]
  for (let i = 1; i < list.length; i++) {
    const A = out[out.length - 1], B = list[i]
    if (A[3] === B[3]) {
      const hiA = A[0] + (A[2] - 1) * A[1], d = B[0] - hiA
      if (d > 0 && (A[2] === 1 || A[1] === d) && (B[2] === 1 || B[1] === d)) { A[1] = d; A[2] += B[2]; continue }
    }
    out.push(B)
  }
  if (out.length > cap) throw new Unsupported('unsupported: too many progressions')
  return out
}

// one backward step through a turn at h
function back(set, h, left, cap) {
  const out = []
  for (const [lo, st, cnt, sg] of set) {
    let l = lo, c = cnt
    if (left) {
      if (lo <= h) { if (cnt === 1) continue; const skip = Math.floor((h - lo) / st) + 1; if (skip >= cnt) continue; l = lo + skip * st; c = cnt - skip }
    } else {
      const hi = lo + (cnt - 1) * st
      if (hi >= h) { if (cnt === 1) continue; const skip = Math.floor((hi - h) / st) + 1; if (skip >= cnt) continue; c = cnt - skip }
    }
    const s = c > 1 ? st : 0, hi = l + (c - 1) * s
    out.push([l, s, c, sg], [chk(2 * h - hi), s, c, -sg])
  }
  return coalesce(out, cap)
}

// Crossings of every turn of a phase as signed material progressions [lo, step, cnt, slope].
// Calls emit(turnIndex, turn, crossings).  Throws Error('illegal ...') on an exterior crease.
export function phaseCrossings(n, phase, emit, stats, cap = 4096) {
  let c = 0, T = -Infinity, m = -Infinity          // checkpoint stage and frontier (see REPORT)
  for (let k = 0; k < phase.length; k++) {
    const { h: H, left } = phase[k]
    if (!Number.isInteger(H)) throw new Error('illegal: non-integer hinge')
    chk(H)
    let set = [[H, 0, 1, 1]], from
    if (H >= T) { from = c; if (stats) stats.fast++ } else { from = k; if (stats) stats.slow++ }
    for (let i = from - 1; i >= 0 && set.length; i--) set = back(set, phase[i].h, phase[i].left, cap)
    for (const [lo, st, cnt] of set) if (lo < 1 || lo + (cnt - 1) * st > n) throw new Error(`illegal: crease outside 1..n at turn ${k} (site ${lo < 1 ? lo : lo + (cnt - 1) * st})`)
    if (stats) { if (set.length > stats.maxAP) stats.maxAP = set.length; if (!set.length) stats.empty++ }
    emit(k, phase[k], set)
    if (H >= T) { if (left) { if (H > m) { T = Math.max(T, 2 * H - m); m = H } } else T = Infinity }
    else { c = k + 1; T = -Infinity; m = left ? H : -Infinity }
  }
}

// A Set of safe integers without V8's 2^24-entry limit (sharded by value).
export class BigSet {
  constructor() { this.shards = Array.from({ length: 256 }, () => new NativeSet()) }
  add(x) { this.shards[x % 256].add(x); return this }
  has(x) { return this.shards[x % 256].has(x) }
  get size() { let s = 0; for (const t of this.shards) s += t.size; return s }
  *[Symbol.iterator]() { for (const t of this.shards) yield* t }
}
class Cover {
  constructor() { this.points = new BigSet(); this.steps = []; this.byStep = new Map() }
  insert(lo, st, cnt) {
    if (cnt === 1) { this.points.add(lo); return }
    let cls = this.byStep.get(st)
    if (!cls) { cls = new Map(); this.byStep.set(st, cls); this.steps.push([st, cls]); this.steps.sort((a, b) => a[0] - b[0]) }
    const r = lo % st, hi = lo + (cnt - 1) * st, iv = cls.get(r)
    if (!iv) { cls.set(r, [lo, hi]); return }
    // merge into sorted disjoint flat list
    const out = []; let a = lo, b = hi, placed = false
    for (let i = 0; i < iv.length; i += 2) {
      const u = iv[i], v = iv[i + 1]
      if (v + st < a) out.push(u, v)
      else if (b + st < u) { if (!placed) { out.push(a, b); placed = true } out.push(u, v) }
      else { if (u < a) a = u; if (v > b) b = v }
    }
    if (!placed) out.push(a, b)
    cls.set(r, out)
  }
  point(x) {
    if (this.points.has(x)) return true
    for (const [d, cls] of this.steps) {
      const iv = cls.get(x % d); if (!iv) continue
      for (let i = 0; i < iv.length; i += 2) if (iv[i] <= x && x <= iv[i + 1]) return true
    }
    return false
  }
  // is {lo + i*st : 0 <= i < cnt} inside the cover?  parent: step whose divisors were already used
  covered(lo, st, cnt, parent = 0) {
    if (cnt === 1) return this.point(lo)
    let rem = [lo, lo + (cnt - 1) * st]
    for (const [d, cls] of this.steps) {
      if (d > st) break
      if (st % d || (parent && parent % d === 0)) continue
      const iv = cls.get(lo % d); if (!iv) continue
      const nx = []
      for (let j = 0; j < rem.length; j += 2) {
        let u = rem[j]; const v = rem[j + 1]
        for (let i = 0; i < iv.length && u <= v; i += 2) {
          const a = iv[i], b = iv[i + 1]
          if (b < u) continue
          if (a > v) break
          if (a > u) nx.push(u, u + Math.floor((a - 1 - u) / st) * st)
          u = u + (Math.floor((b - u) / st) + 1) * st
        }
        if (u <= v) nx.push(u, v)
      }
      rem = nx
      if (!rem.length) return true
    }
    for (let j = 0; j < rem.length; j += 2) {
      const u = rem[j], v = rem[j + 1], c = (v - u) / st + 1
      if (c <= 2) { if (!this.point(u)) return false; if (c === 2 && !this.point(v)) return false }
      else {
        if (!this.covered(u, 2 * st, Math.ceil(c / 2), st)) return false
        if (!this.covered(u + st, 2 * st, Math.floor(c / 2), st)) return false
      }
    }
    return true
  }
  all(n, forceResidues = false) {
    if (!this.steps.length || (n <= 1 << 20 && !forceResidues)) { for (let j = 1; j <= n; j++) if (!this.point(j)) return j; return 0 }
    const d = this.steps[0][0]
    if (d > 5e7) throw new Unsupported('unsupported: least period too large for the final cover test')
    for (let r = 0; r < d; r++) {
      const first = r === 0 ? d : r
      if (first > n) continue
      if (!this.covered(first, d, Math.floor((n - first) / d) + 1)) return first   // some site in this class
    }
    return 0
  }
}

// target: {first:'M'|'V', pleat:boolean} as in Codex's retarget: uniform, or alternate with site 1 = first.
export function verify(n, phases, { first = 'M', pleat = false } = {}, opt = {}) {
  const wantM = j => pleat ? ((first === 'M') === (j % 2 === 1)) : first === 'M'
  const C = new Cover()
  const stats = { cost: 0, phases: 0, fast: 0, slow: 0, maxAP: 0, empty: 0, writes: 0, wrongWrites: 0 }
  try {
    for (let q = phases.length - 1; q >= 0; q--) {
      const ph = phases[q]
      if (!ph.length) continue
      stats.phases++; stats.cost += ph.length
      const good = [], bad = []
      phaseCrossings(n, ph, (k, t, set) => {
        for (const [lo, st, cnt, sg] of set) {
          const isM = (t.sense === 'M') === (sg > 0)
          stats.writes += cnt
          if (pleat && cnt > 1 && st % 2) {
            const c0 = Math.ceil(cnt / 2), c1 = Math.floor(cnt / 2)
            ;(isM === wantM(lo) ? good : bad).push(lo, c0 > 1 ? 2 * st : 0, c0)
            ;(isM === wantM(lo + st) ? good : bad).push(lo + st, c1 > 1 ? 2 * st : 0, c1)
          } else (isM === wantM(lo) ? good : bad).push(lo, st, cnt)
        }
      }, stats, opt.cap)
      for (let i = 0; i < bad.length; i += 3) {
        stats.wrongWrites += bad[i + 2]
        if (!C.covered(bad[i], bad[i + 1], bad[i + 2])) return { ok: false, reason: `wrong final sign in progression ${bad[i]}+${bad[i + 1]}k (phase ${q})`, stats }
      }
      for (let i = 0; i < good.length; i += 3) C.insert(good[i], good[i + 1], good[i + 2])
    }
    const miss = C.all(n, opt.forceResidues)
    if (miss) return { ok: false, reason: `site never correctly written (class of ${miss})`, stats }
  } catch (e) {
    if (e instanceof Unsupported) return { ok: false, unsupported: true, reason: e.message, stats }
    if (/^illegal/.test(e.message)) return { ok: false, reason: e.message, stats }
    throw e
  }
  stats.periods = C.steps.length; stats.points = C.points.size
  return { ok: true, stats }
}
