// Exhaustive simulator for 1D simple folds (Arkin et al. 2004, section 2).
// A state is a flat folded state of the strip: the set F of creases already
// folded (which fixes every panel's position once panel 0 is pinned) plus the
// above/below relation of every pair of panels that overlap in positive length.
//
// A fold is (x, S, sense): x a coordinate, S a non-empty set of still-straight
// prescribed creases lying at x, sense "up" or "down".  The strip is cut at S;
// each piece is coloured A (leaves its S-creases to the left of x) or B (to
// the right); a piece coloured both ways makes the fold invalid.  The fold
// rotates A relative to B by 180 degrees about x.  One of the two classes must
// lie wholly on its own side of x (the "moving" class Mv); for sense "up"
// nothing outside Mv may lie above any panel of Mv (else the rigid rotation
// collides), and afterwards Mv, reflected through x, lies on top of everything
// it overlaps.  "down" is the mirror image.  With sense "up" the collision
// rule forces S to be exactly the top l layers passing through x, which is the
// paper's "number l of layers to be folded"; mode 'subset' enumerates arbitrary
// S and is used to check that claim.
//
// opts.model: 'some' (default) | 'all' | 'one'
// opts.enumerate: 'prefix' (default) | 'subset'
// opts.strict: if true, forbid folds where a non-moving already-folded crease
//   (a "hook") sits exactly at x above or between the creased layers.

export function makeStrip(pattern, lengths) {
  const n = pattern.length
  const L = lengths ?? Array(n + 1).fill(1)
  if (L.length !== n + 1) throw new Error('lengths')
  // req[c] for crease c=1..n : +1 = V, -1 = M
  const req = [0, ...[...pattern].map(ch => (ch === 'V' ? 1 : -1))]
  return { n, L, req, P: n + 1 }
}

export function geometry(strip, F) {
  const { n, L } = strip
  const lo = new Array(n + 1), hi = new Array(n + 1), dir = new Array(n + 1)
  const cx = new Array(n + 2)
  let x = 0, d = 1
  cx[0] = 0
  for (let k = 0; k <= n; k++) {
    if (k > 0 && F[k]) d = -d
    const y = x + d * L[k]
    lo[k] = Math.min(x, y); hi[k] = Math.max(x, y); dir[k] = d
    x = y
    cx[k + 1] = x
  }
  return { lo, hi, dir, cx } // cx[c] = coordinate of crease c (c=1..n); cx[0], cx[n+1] ends
}

export function initialState(strip) {
  return { F: new Uint8Array(strip.n + 1), ord: new Int8Array(strip.P * strip.P) }
}
export function key(st, posOnly) { return posOnly ? st.F.join('') : st.F.join('') + ':' + Array.from(st.ord, v => (v + 1)).join('') }
export function isFull(st) { for (let c = 1; c < st.F.length; c++) if (!st.F[c]) return false; return true }

function overlap(g, i, j) { return Math.min(g.hi[i], g.hi[j]) > Math.max(g.lo[i], g.lo[j]) }

// Enumerate all valid folds from a state; returns array of {x, S, sense, l, next}
export function folds(strip, st, opts = {}) {
  const model = opts.model ?? 'some'
  const posOnly = model === 'pos'
  const enumerate = posOnly ? 'subset' : (opts.enumerate ?? 'prefix')
  const { n, P, req } = strip
  const g = geometry(strip, st.F)
  const ord = st.ord
  const out = []
  const byX = new Map()
  for (let c = 1; c <= n; c++) if (!st.F[c]) {
    if (!byX.has(g.cx[c])) byX.set(g.cx[c], [])
    byX.get(g.cx[c]).push(c)
  }
  for (const [x, creases] of byX) {
    // through-layers at x
    const items = creases.map(c => ({ c, left: g.hi[c - 1] === x ? c - 1 : c }))
    for (let p = 0; p < P; p++) if (g.lo[p] < x && x < g.hi[p]) items.push({ c: 0, left: p })
    for (const sense of [1, -1]) {
      // sort from the side the rotation goes through: up => top first
      const sorted = items.slice().sort((a, b) => -sense * ord[a.left * P + b.left])
      const candidates = []
      if (enumerate === 'prefix') {
        const S = []
        for (let l = 1; l <= sorted.length; l++) {
          const it = sorted[l - 1]
          if (!it.c) break
          S.push(it.c)
          if (model === 'one' && l > 1) break
          if (model === 'all' && l < sorted.length) continue
          if (model === 'oneOrAll' && l > 1 && l < sorted.length) continue
          candidates.push(S.slice())
        }
      } else {
        const k = creases.length
        for (let m = 1; m < (1 << k); m++) candidates.push(creases.filter((_, i) => (m >> i) & 1))
      }
      for (const S0 of candidates) {
        const S = S0.slice().sort((a, b) => a - b)
        // crease directions
        let ok = true
        for (const c of S) if (g.dir[c - 1] * sense !== req[c]) { ok = false; break }
        if (!ok) continue
        // colour pieces
        const cls = new Int8Array(P) // 1 = A (left), 2 = B (right)
        const bounds = [0, ...S, n + 1]
        for (let b = 0; b + 1 < bounds.length && ok; b++) {
          const s = bounds[b], e = bounds[b + 1] - 1 // panels s..e
          let col = 0
          if (b > 0) col = g.hi[s] === x && g.lo[s] < x ? 1 : 2
          if (b + 2 < bounds.length) {
            const col2 = g.hi[e] === x && g.lo[e] < x ? 1 : 2
            if (col && col !== col2) { ok = false; break }
            col = col2
          }
          for (let p = s; p <= e; p++) cls[p] = col
        }
        if (!ok) continue
        let Aok = true, Bok = true
        for (let p = 0; p < P; p++) {
          if (cls[p] === 1 && g.hi[p] > x) Aok = false
          if (cls[p] === 2 && g.lo[p] < x) Bok = false
        }
        const mvCls = Aok ? 1 : Bok ? 2 : 0
        if (!mvCls) continue
        // collision: nothing non-moving above (sense up) a moving panel
        if (!posOnly) for (let p = 0; p < P && ok; p++) if (cls[p] === mvCls)
          for (let q = 0; q < P; q++) if (cls[q] !== mvCls && ord[q * P + p] === sense) { ok = false; break }
        if (!ok) continue
        if (opts.strict) {
          // forbid a non-moving folded crease exactly at x lying above the
          // lowest creased layer (i.e. above or between the creased layers)
          for (let c = 1; c <= n && ok; c++) {
            if (!st.F[c] || g.cx[c] !== x || cls[c] === mvCls) continue
            // hook panels c-1,c both on the non-moving side; compare with the
            // non-moving half of each creased layer
            for (const s of S) {
              const half = cls[s - 1] === mvCls ? s : s - 1
              if (overlap(g, half, c) && ord[c * P + half] === sense) { ok = false; break }
              if (overlap(g, half, c - 1) && ord[(c - 1) * P + half] === sense) { ok = false; break }
            }
          }
          if (!ok) continue
        }
        // build next state
        const F2 = st.F.slice()
        for (const c of S) F2[c] = 1
        if (posOnly) { out.push({ x, S, sense, l: S.length, next: { F: F2, ord } }); continue }
        const g2 = geometry(strip, F2)
        const ord2 = new Int8Array(P * P)
        // reference class for comparing: was panel 0 moved? geometry pins panel 0,
        // so if panel 0 is in the moving class the picture is the mirror image:
        // the whole state is rotated by 180 degrees about x, which reverses all
        // above/below relations.  Handle by computing relations in the frame
        // where the non-moving class is fixed, then flipping if needed.
        const flip = cls[0] === mvCls ? -1 : 1
        for (let p = 0; p < P; p++) for (let q = p + 1; q < P; q++) {
          if (!overlap(g2, p, q)) continue
          let v
          const mp = cls[p] === mvCls, mq = cls[q] === mvCls
          if (mp && mq) v = -ord[p * P + q]
          else if (!mp && !mq) v = ord[p * P + q]
          else v = mp ? sense : -sense
          v *= flip
          if (v === 0) throw new Error('lost relation')
          ord2[p * P + q] = v; ord2[q * P + p] = -v
        }
        out.push({ x, S, sense, l: S.length, next: { F: F2, ord: ord2 } })
      }
    }
  }
  return out
}

// BFS minimum number of folds; returns {min, seq, states}
export function minFolds(strip, opts = {}) {
  const posOnly = opts.model === 'pos'
  const s0 = initialState(strip)
  if (strip.n === 0) return { min: 0, seq: [], states: 1 }
  let frontier = [s0]
  const seen = new Map([[key(s0, posOnly), null]])
  for (let depth = 1; frontier.length; depth++) {
    const nextF = []
    for (const st of frontier) {
      const k0 = key(st, posOnly)
      for (const f of folds(strip, st, opts)) {
        const k = key(f.next, posOnly)
        if (seen.has(k)) continue
        seen.set(k, { prev: k0, f })
        if (isFull(f.next)) {
          const seq = []
          for (let kk = k; seen.get(kk); kk = seen.get(kk).prev) {
            const { f } = seen.get(kk)
            seq.unshift({ x: f.x, S: f.S, sense: f.sense })
          }
          return { min: depth, seq, states: seen.size }
        }
        nextF.push(f.next)
      }
    }
    frontier = nextF
    if (opts.maxStates && seen.size > opts.maxStates) return { min: NaN, states: seen.size }
  }
  return { min: Infinity, seq: null, states: seen.size }
}

// brute-force flat-foldability of a 1D pattern (independent of the fold code):
// search for a linear order of panels consistent with all creases folded.
export function flatFoldable(strip) {
  const { n, P, req } = strip
  const g = geometry(strip, new Uint8Array(n + 1).fill(1))
  // insert panels one at a time into a total order (list bottom->top); check
  // crossing conditions at the end via pairwise tests on a full order.
  // Conditions on a total order `lev`:
  //  (a) crease c between panels c-1,c at x: direction: panel c-1 has dir d.
  //      going along the strip the fold turns up iff lev[c] > lev[c-1]; with
  //      d=+1 (top side up) turning up is a valley.
  //  (b) no panel q with lo<x<hi strictly between lev[c-1] and lev[c].
  //  (c) two creases c,c' at same x on the same side nest or are disjoint.
  const order = []
  function valid(lev) {
    for (let c = 1; c <= n; c++) {
      const x = g.cx[c]
      const up = lev[c] > lev[c - 1] ? 1 : -1
      if (g.dir[c - 1] * up !== req[c]) return false
      const a = Math.min(lev[c], lev[c - 1]), b = Math.max(lev[c], lev[c - 1])
      for (let q = 0; q < P; q++) if (g.lo[q] < x && x < g.hi[q] && lev[q] > a && lev[q] < b) return false
      const sideC = g.hi[c] === x ? -1 : 1
      for (let c2 = c + 1; c2 <= n; c2++) if (g.cx[c2] === x) {
        const side2 = g.hi[c2] === x ? -1 : 1
        if (side2 !== sideC) continue
        const a2 = Math.min(lev[c2], lev[c2 - 1]), b2 = Math.max(lev[c2], lev[c2 - 1])
        const in1 = a2 > a && a2 < b, in2 = b2 > a && b2 < b
        if (in1 !== in2) return false
      }
    }
    return true
  }
  function rec(k) {
    if (k === P) {
      const lev = new Array(P)
      order.forEach((p, i) => { lev[p] = i })
      return valid(lev)
    }
    for (let i = 0; i <= order.length; i++) {
      order.splice(i, 0, k)
      if (rec(k + 1)) { order.splice(i, 1); return true }
      order.splice(i, 1)
    }
    return false
  }
  return rec(0)
}

// apply a specific fold (S given as crease list, sense +1/-1); null if invalid
export function apply(strip, st, S, sense, opts = {}) {
  const want = S.slice().sort((a, b) => a - b).join(',')
  for (const f of folds(strip, st, opts)) if (f.sense === sense && f.S.join(',') === want) return f.next
  return null
}
