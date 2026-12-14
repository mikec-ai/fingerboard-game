// Independent simulator for whole-side folds of the integer line (referee copy).
// Written from the rules on page 2 of note.tex only; no Codex replay code was read.
//
// State of one phase: the folded line is a piecewise-linear map material -> world
// with slopes +-1.  We keep the sorted material breakpoints X[k], their world
// positions W[k], a flag T[k] (1 = folded tip, 0 = the neutral anchor that only
// pins the map down) and the orientations of the two unbounded rays.
// A turn {h,left,sense}: reflect every point with world<h (left) or world>h
// (right) by z -> 2h-z.  A material site on the hinge that is not a tip is
// creased: sense if material order = world order there, opposite otherwise.
export class Line {
  constructor(cap = 1024) { this.cap = cap; this.alloc(cap); this.reset() }
  alloc(cap) {
    this.X = new Float64Array(cap); this.W = new Float64Array(cap); this.T = new Uint8Array(cap)
    this.X2 = new Float64Array(cap); this.W2 = new Float64Array(cap); this.T2 = new Uint8Array(cap)
  }
  grow() {
    const {X, W, T, len} = this
    this.cap *= 2; this.alloc(this.cap)
    this.X.set(X.subarray(0, len)); this.W.set(W.subarray(0, len)); this.T.set(T.subarray(0, len))
  }
  reset() { this.len = 1; this.X[0] = 0; this.W[0] = 0; this.T[0] = 0; this.oL = 1; this.oR = 1 }
  // Returns number of tips lying on the hinge (strict violations).  Calls
  // crease(x, rising) for every site bent by this turn, in material order.
  fold(h, left, crease) {
    if (2 * this.len + 4 > this.cap) this.grow()
    const {X, W, T, X2, W2, T2, len} = this
    let n = 0, contacts = 0
    const refl = left ? (w => w < h ? 2 * h - w : w) : (w => w > h ? 2 * h - w : w)
    // left ray: worlds strictly beyond W[0] on the side given by oL
    {
      const w0 = W[0]
      if (this.oL > 0 ? h < w0 : h > w0) {
        const x = X[0] - Math.abs(w0 - h)
        crease(x, this.oL > 0)
        X2[n] = x; W2[n] = h; T2[n] = 1; n++
      }
    }
    for (let k = 0; k < len; k++) {
      const w = W[k]
      if (w === h) {
        if (T[k]) { contacts++; X2[n] = X[k]; W2[n] = h; T2[n] = 1; n++ }
        else {
          // neutral anchor on the hinge: it is an ordinary straight site
          const o = k > 0 ? (W[k] > W[k - 1]) : this.oL > 0
          crease(X[k], o); X2[n] = X[k]; W2[n] = h; T2[n] = 1; n++
        }
      } else { X2[n] = X[k]; W2[n] = refl(w); T2[n] = T[k]; n++ }
      if (k + 1 < len) {
        const v = W[k + 1]
        if ((w < h && v > h) || (w > h && v < h)) {
          const x = X[k] + Math.abs(w - h)
          crease(x, v > w)
          X2[n] = x; W2[n] = h; T2[n] = 1; n++
        }
      }
    }
    {
      const w1 = W[len - 1]
      if (this.oR > 0 ? h > w1 : h < w1) {
        const x = X[len - 1] + Math.abs(h - w1)
        crease(x, this.oR > 0)
        X2[n] = x; W2[n] = h; T2[n] = 1; n++
      }
    }
    // far ends: left ray goes to world -inf if oL>0 else +inf; right ray to +inf if oR>0
    const leftFarLow = this.oL > 0, rightFarLow = !(this.oR > 0)
    if (leftFarLow === left) this.oL = -this.oL
    if (rightFarLow === left) this.oR = -this.oR
    this.X = X2; this.W = W2; this.T = T2; this.X2 = X; this.W2 = W; this.T2 = T; this.len = n
    return contacts
  }
}

// Run a whole program.  phases: iterable of arrays of {h,left,sense}.
// Returns {ok, reason, turns, phases, ink} ; ink[x] in {0 blank,1 M,2 V} for x in 1..n.
export function run(n, phases, {strict = true, ink = null, line = null, onPhase = null} = {}) {
  ink ??= new Uint8Array(n + 2)
  line ??= new Line()
  let turns = 0, count = 0, bad = null, maxTips = 0, bends = 0
  for (const phase of phases) {
    line.reset(); count++
    for (const t of phase) {
      turns++
      if (!Number.isSafeInteger(t.h) || typeof t.left !== 'boolean' || (t.sense !== 'M' && t.sense !== 'V'))
        return {ok: false, reason: `malformed turn in phase ${count}`}
      const s = t.sense === 'M' ? 1 : 2
      const c = line.fold(t.h, t.left, (x, rising) => {
        bends++
        if (x < 1 || x > n) bad ??= `exterior bend at ${x} in phase ${count}`
        else ink[x] = rising ? s : 3 - s
      })
      if (c && strict) bad ??= `old tip on hinge ${t.h} in phase ${count}`
      if (bad) return {ok: false, reason: bad, turns, phases: count}
    }
    if (line.len > maxTips) maxTips = line.len
    if (onPhase) onPhase(count, phase, line)
  }
  return {ok: true, turns, phases: count, ink, maxTips, bends}
}

export function target(motif, x) { return motif[(x - 1) % motif.length] === 'M' ? 1 : 2 }
export function matches(n, ink, motif) {
  for (let x = 1; x <= n; x++) if (ink[x] !== target(motif, x)) return x
  return 0
}
