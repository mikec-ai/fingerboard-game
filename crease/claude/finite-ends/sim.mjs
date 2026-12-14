// Flat-folded strip simulator with explicit layer order, written from the paper's
// section 1 (Cardinal et al., "Algorithmic Folding Complexity") and nothing else.
//
// Material: vertices 0..len-1 joined by unit panels.  Sites 1..n are the vertices
// pad+1..pad+n.  With rays=true each end carries a rigid pad of 2n+6 extra panels whose
// vertices may never be creased; a pad is longer than any stack of the n+1 real panels can
// reach, so it behaves exactly like a ray of the infinite line.  With rays=false the strip
// is the finite segment [0, n+1] and a paper end may lie at a hinge.
//
// State: x[v] world position of each vertex, and for every world unit interval the list of
// panels lying there, bottom to top.
//
// fold(h, opts):
//   side  'R' | 'L'   which side of the hinge moves
//   dir   'up' | 'down'  the moving part swings over the top (a valley seen from above) or
//                        under the bottom (a mountain seen from above)
//   count 'all' or j>=1  'all' = every layer at the hinge (candidates A and B);
//                        j = the j crossings nearest the top (dir up) or the bottom (dir
//                        down), i.e. the paper's some-layers fold and candidate C
//   sense 'M' | 'V' | undefined   sign given to a forward layer.  If undefined it is tied to
//                        dir (up = V, down = M) as in the paper's Fig. 2.  For count='all'
//                        the geometry does not depend on dir, so sense is a free choice.
// A crossing is a vertex at the hinge whose two panels lie on opposite sides (a straight
// vertex).  Vertices already bent there are tangent and are not creased again.
// Returns {ok:false, why} without changing the state if the fold is illegal.
export class Strip {
  constructor(n, { rays = false, pad = null, padRight = null } = {}) {
    // padRight (optional) gives a ray on the right end only: used for a pile whose far edge carries the rays
    this.n = n; this.rays = rays
    this.pad = rays ? (pad ?? 2 * n + 6) : 0
    this.len = n + 2 * this.pad + 2 + (padRight ?? 0)
    this.x = Array.from({ length: this.len }, (_, v) => v - this.pad)
    this.lay = new Map()
    for (let p = 0; p < this.len - 1; p++) this.lay.set(this.x[p], [p])
    this.mark = new Array(n + 1).fill('x')      // 'x' blank, 'M', 'V' in material frame
    this.stack = []                              // snapshots for unfolding
    this.folds = 0
    this.log = []
  }
  site(i) { return i + this.pad }
  pos(i) { return this.x[this.site(i)] }
  lo(p) { return Math.min(this.x[p], this.x[p + 1]) }
  isSite(v) { const i = v - this.pad; return i >= 1 && i <= this.n }
  straight(v) { return v > 0 && v < this.len - 1 && this.x[v - 1] !== this.x[v + 1] }
  extent() { let a = Infinity, b = -Infinity; for (let v = this.pad; v <= this.pad + this.n + 1; v++) { a = Math.min(a, this.x[v]); b = Math.max(b, this.x[v]) } return [a, b] }
  crossings(h) { const out = []; for (let v = 1; v < this.len - 1; v++) if (this.x[v] === h && this.straight(v)) out.push(v); return out }
  // every material vertex at world position h, with its status
  at(h) { const out = []; for (let v = 0; v < this.len; v++) if (this.x[v] === h) out.push({ v, site: this.isSite(v) ? v - this.pad : null, straight: this.straight(v), end: v === 0 || v === this.len - 1 }); return out }
  fold(h, { side = 'R', dir = 'up', count = 'all', sense, dry = false } = {}) {
    const x = this.x, len = this.len
    const cross = this.crossings(h)
    if (!cross.length) return { ok: false, why: 'no straight vertex at the hinge' }
    const onMove = p => side === 'R' ? this.lo(p) >= h : this.lo(p) < h
    // the panel of crossing v that lies on the moving side
    const movPanel = v => onMove(v - 1) ? v - 1 : v
    const adj = side === 'R' ? h : h - 1                // unit interval next to the hinge on the moving side
    const order = this.lay.get(adj) ?? []
    let chosen
    if (count === 'all') chosen = cross
    else {
      const rank = v => order.indexOf(movPanel(v))
      const sorted = [...cross].sort((a, b) => dir === 'up' ? rank(b) - rank(a) : rank(a) - rank(b))
      if (count > sorted.length) return { ok: false, why: 'fewer crossings than requested' }
      chosen = sorted.slice(0, count)
    }
    // pieces of the moving side: maximal runs of consecutive moving-side panels not separated by a crossing
    const moving = new Uint8Array(len - 1)
    const chosenSet = new Set(chosen)
    if (count === 'all') { for (let p = 0; p < len - 1; p++) if (onMove(p)) moving[p] = 1 }
    else {
      for (const v of chosen) {
        // walk from the moving panel away from the crossing until the next crossing or the end
        const start = movPanel(v), step = start === v ? 1 : -1
        for (let p = start; p >= 0 && p < len - 1; p += step) {
          moving[p] = 1
          const far = step === 1 ? p + 1 : p            // vertex at the far end of panel p
          if (far === 0 || far === len - 1) break
          if (x[far] === h && this.straight(far)) { if (!chosenSet.has(far)) return { ok: false, why: 'a moving piece is attached through a crossing that is not folded' }; break }
        }
      }
      // moving panels must lie above (up) / below (down) every staying panel on the moving side
      for (const [k, list] of this.lay) {
        if (side === 'R' ? k < h : k >= h) continue
        let seenStay = false, seenMove = false
        const seq = dir === 'up' ? list : [...list].reverse()
        for (const p of seq) { if (moving[p]) seenMove = true; else { if (seenMove) return { ok: false, why: 'a staying layer lies on the far side of a moving layer' }; seenStay = true } }
      }
    }
    for (const v of chosen) if (!this.isSite(v)) return { ok: false, why: `would crease material vertex ${v - this.pad}, which is not a site` }
    if (dry) return { ok: true, chosen: chosen.map(v => { const forward = x[v - 1] < x[v], s = sense ?? (dir === 'up' ? 'V' : 'M'); return [v - this.pad, forward ? s : (s === 'M' ? 'V' : 'M')] }) }
    // commit
    this.stack.push({ x: x.slice(), lay: new Map([...this.lay].map(([k, l]) => [k, l.slice()])) })
    const written = []
    for (const v of chosen) {
      const forward = x[v - 1] < x[v]
      const s = sense ?? (dir === 'up' ? 'V' : 'M')
      const m = forward ? s : (s === 'M' ? 'V' : 'M')
      this.mark[v - this.pad] = m; written.push([v - this.pad, m])
    }
    // lift moving panels out of their intervals (keeping order), reflect, and lay them down reversed
    const lifted = new Map()
    for (const [k, list] of this.lay) {
      const mv = list.filter(p => moving[p]); if (!mv.length) continue
      lifted.set(k, mv); const rest = list.filter(p => !moving[p])
      if (rest.length) this.lay.set(k, rest); else this.lay.delete(k)
    }
    const mv = new Uint8Array(len)
    for (let p = 0; p < len - 1; p++) if (moving[p]) { mv[p] = 1; mv[p + 1] = 1 }
    for (let v = 0; v < len; v++) if (mv[v] && x[v] !== h) x[v] = 2 * h - x[v]
    for (const [k, list] of lifted) {
      const k2 = 2 * h - k - 1, cur = this.lay.get(k2) ?? [], rev = [...list].reverse()
      this.lay.set(k2, dir === 'up' ? cur.concat(rev) : rev.concat(cur))
    }
    this.folds++; this.log.push({ h, side, dir, count, written })
    return { ok: true, written }
  }
  unfold(k = 1) { for (let i = 0; i < k; i++) { const s = this.stack.pop(); this.x = s.x; this.lay = s.lay } }
  unfoldAll() { this.unfold(this.stack.length) }
  depth() { return this.stack.length }
  string() { return this.mark.slice(1).join('') }
  wrong(target = 'M') { let c = 0; for (let i = 1; i <= this.n; i++) if (this.mark[i] !== target) c++; return c }
  // consistency check of the layer structure (used by the self-test)
  check() {
    let count = 0
    for (const [k, list] of this.lay) for (const p of list) { count++; if (this.lo(p) !== k) return `panel ${p} filed under ${k} but lies at ${this.lo(p)}` }
    if (count !== this.len - 1) return 'panel count'
    for (let v = 0; v < this.len - 1; v++) if (Math.abs(this.x[v] - this.x[v + 1]) !== 1) return 'panel stretched'
    // non-crossing: at a bent vertex the two panels are nested consistently with every other bent pair at the same place
    for (let v = 1; v < this.len - 1; v++) if (!this.straight(v)) {
      const k = this.lo(v - 1), list = this.lay.get(k), a = list.indexOf(v - 1), b = list.indexOf(v)
      const [i, j] = a < b ? [a, b] : [b, a]
      for (let w = v + 1; w < this.len - 1; w++) if (!this.straight(w) && this.x[w] === this.x[v] && this.lo(w - 1) === k) {
        const c = list.indexOf(w - 1), d = list.indexOf(w), [e, f] = c < d ? [c, d] : [d, c]
        if ((i < e && e < j && j < f) || (e < i && i < f && f < j)) return `creases ${v} and ${w} interleave`
      }
    }
    return null
  }
}
