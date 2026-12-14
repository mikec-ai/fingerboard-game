// Literal replays of the constructions in Cardinal et al., "Algorithmic Folding Complexity":
// Lemma 1 (zig-zag) for n = 1..64 and the Theorem 1 algorithm for n = 2^k - 1, k = 4..7,
// under each candidate semantics.  node paper.mjs [kmax]
//   A  infinite line, every layer at the hinge folds
//   B  finite strip,  every layer at the hinge folds
//   C  infinite line, some-layers folds allowed (top j going up or bottom j going down)
// and, for Theorem 1, three readings of "mountain-fold 2i+1 times" on the pile:
//   seq     the folds are made one after another with no unfolding (all-unfold, literal)
//   rewind  each fold is undone before the next (needs the reverse-unfold model)
//   repile  unfold completely and rebuild the pile before every fold (all-unfold, honest)
import { Strip } from './sim.mjs'
const lg = Math.log2
const out = []
const say = o => { out.push(o); console.log(JSON.stringify(o)) }

// ---------- helpers ----------
function bestSense(s, h) { // sense that fixes the most sites at hinge h (ties: 'M')
  let g = 0
  for (const v of s.crossings(h)) { if (!s.isSite(v)) continue; const i = v - s.pad, fwd = s.x[v - 1] < s.x[v]; g += (fwd ? 1 : -1) }
  return g >= 0 ? 'M' : 'V'
}
function gainOf(s, h, sense) { let g = 0; for (const v of s.crossings(h)) { if (!s.isSite(v)) continue; const i = v - s.pad, fwd = s.x[v - 1] < s.x[v]; const m = fwd ? sense : (sense === 'M' ? 'V' : 'M'); g += (m === 'M' ? (s.mark[i] !== 'M' ? 1 : 0) : (s.mark[i] === 'M' ? -1 : 0)) } return g }
function greedySense(s, h) { return gainOf(s, h, 'M') >= gainOf(s, h, 'V') ? 'M' : 'V' }
const allBent = s => { for (let i = 1; i <= s.n; i++) if (s.straight(s.site(i))) return false; return true }

// ---------- Lemma 1 ----------
// n + 1 = 2^k + r, 0 <= r < 2^k.  Paper: mountain at floor(r/2), valley at r, then halve the 2^k part.
function halve(s, a, b, mode) { // fold the world interval [a,b] (length a power of two) in half until unit width
  let folds = 0
  while (b - a > 1) {
    const h = (a + b) / 2
    let r = s.fold(h, { side: 'L', dir: 'up', count: 'all' })
    if (!r.ok && mode === 'C') { // try every some-layers variant, keep the one that creases most
      let best = null
      for (const side of ['L', 'R']) for (const dir of ['up', 'down']) for (let j = s.crossings(h).length; j >= 1 && !best; j--) {
        const t = s.fold(h, { side, dir, count: j }); if (t.ok) { best = { side, dir, j, moved: side }; s.unfold(1); s.folds--; s.log.pop() }
      }
      if (best) { r = s.fold(h, { side: best.side, dir: best.dir, count: best.j }); if (r.ok && best.side === 'R') { folds++; b = h; continue } }
    }
    if (!r.ok) return { ok: false, why: r.why, at: h, folds }
    folds++; a = h
  }
  return { ok: true, folds }
}
function lemma1(n, model, variant) {
  const s = new Strip(n, { rays: model !== 'B' })
  const k = Math.floor(lg(n + 1)), r = n + 1 - 2 ** k
  let folds = 0
  const fail = (why, at) => ({ n, model, variant, legal: false, why, atFold: folds + 1, hinge: at })
  if (variant === 'zigzag' || variant === 'zigzag-some') {
    if (r > 0) {
      const z = Math.floor(r / 2)
      if (variant === 'zigzag') {
        if (z > 0) { const t = s.fold(z, { side: 'L', dir: 'down', count: 'all', sense: 'M' }); if (!t.ok) return fail(t.why, z); folds++ }
        const t = s.fold(r, { side: 'L', dir: 'up', count: 'all', sense: 'V' }); if (!t.ok) return fail(t.why, r); folds++
      } else { // the zig-zag as a folded state: valley at r through everything, then the top layer alone at floor(r/2)
        const t = s.fold(r, { side: 'L', dir: 'up', count: 'all' }); if (!t.ok) return fail(t.why, r); folds++
        if (z > 0) { const hz = s.pos(z); const u = s.fold(hz, { side: 'R', dir: 'up', count: 1 }); if (!u.ok) return fail(u.why, hz); folds++ }
      }
    }
    const hres = halve(s, r, r + 2 ** k, model); folds += hres.folds
    if (!hres.ok) return fail(hres.why, hres.at)
  } else if (variant === 'no-zigzag') { // fold at r, then halve
    if (r > 0) { const t = s.fold(r, { side: 'L', dir: 'up', count: 'all' }); if (!t.ok) return fail(t.why, r); folds++ }
    const hres = halve(s, r, r + 2 ** k, model); folds += hres.folds
    if (!hres.ok) return fail(hres.why, hres.at)
  } else if (variant === 'centred') { // ours, n odd: centre, then the remainder, then halve towards the rays
    if (n % 2 === 0) return { n, model, variant, legal: false, why: 'n even: no centre crease' }
    const c = (n + 1) / 2, j = Math.floor(lg(c)), rr = c - 2 ** j
    let t = s.fold(c, { side: 'L', count: 'all' }); if (!t.ok) return fail(t.why, c); folds++
    if (rr > 0) { t = s.fold(c + rr, { side: 'L', count: 'all' }); if (!t.ok) return fail(t.why, c + rr); folds++ }
    let a = c + rr, b = n + 1
    while (b - a > 1) { const h = (a + b) / 2; t = s.fold(h, { side: 'L', count: 'all' }); if (!t.ok) return fail(t.why, h); folds++; a = h }
  }
  return { n, model, variant, legal: true, allBent: allBent(s), folds, bound: 1 + Math.ceil(lg(n + 1)), layerCheck: s.check() }
}

// ---------- Theorem 1 ----------
// Returns a report for one (k, model, reading).
function theorem1(k, model, reading, order = 'asc') {
  const n = 2 ** k - 1, s = new Strip(n, { rays: model !== 'B' })
  const rep = { k, n, model, reading, order, legal: true, phases: [] }
  let flagged = new Set()                         // '+' sites: creased as pile edges, sign not trusted
  const needs = i => s.mark[i] !== 'M' || flagged.has(i)
  const fail = (phase, what, r, h) => { rep.legal = false; rep.failure = { phase, what, why: r.why, hinge: h, foldNumber: s.folds + 1, sitesAtHinge: s.at(h).filter(q => q.site).map(q => q.site), nonSitesAtHinge: s.at(h).filter(q => !q.site && q.straight).map(q => q.v - s.pad) }; return rep }
  // one phase: pile by the hinge list H (world hinges given as functions of the state), then fix
  function phase(name, pileHinges) {
    const before = s.folds
    const edges = new Set()
    const doPile = () => {
      for (const pick of pileHinges) {
        const h = typeof pick === 'function' ? pick() : pick
        if (h === null) continue
        const r = s.fold(h, { side: h <= (s.extent()[0] + s.extent()[1]) / 2 ? 'L' : 'R', count: 'all', sense: greedySense(s, h) })
        if (!r.ok) return { r, h }
        for (const [i] of r.written) edges.add(i)
      }
      return null
    }
    let bad = doPile(); if (bad) return fail(name, 'pile', bad.r, bad.h)
    const pileFolds = s.folds - before
    const [lo, hi] = s.extent()
    // positions that carry a wrong or '+' site (pile edges themselves are excluded: they are bent)
    const want = new Map()                         // world position -> a reference site there
    for (let i = 1; i <= n; i++) if (needs(i) && !edges.has(i) && s.straight(s.site(i))) { const p = s.pos(i); if (!want.has(p)) want.set(p, i) }
    let ps = [...want.keys()].sort((a, b) => a - b)
    if (order === 'desc') ps.reverse()
    if (order === 'inside-out') { const m = (lo + hi) / 2; ps.sort((a, b) => Math.abs(a - m) - Math.abs(b - m) || a - b) }
    if (order === 'outside-in') { const m = (lo + hi) / 2; ps.sort((a, b) => Math.abs(b - m) - Math.abs(a - m) || a - b) }
    const pileString = () => { let t = ''; for (let p = lo + 1; p < hi; p++) { const here = s.at(p).filter(q => q.site); t += here.some(q => flagged.has(q.site)) ? '+' : here.every(q => s.mark[q.site] === 'M') ? 'M' : here.every(q => (s.mark[q.site] === 'V') === (s.x[q.v - 1] < s.x[q.v])) ? 'V' : here.some(q => s.mark[q.site] !== 'M') ? 'v' : 'M' } return t }
    const pile = hi - lo <= 140 ? pileString() : `(width ${hi - lo})`
    let fixFolds = 0, repileFolds = 0
    const hingesUsed = pileHinges.map(pk => null)
    for (const p0 of ps) {
      const ref = want.get(p0)
      if (reading === 'repile' && fixFolds > 0) { s.unfoldAll(); const b2 = s.folds; bad = doPile(); if (bad) return fail(name, 'repile', bad.r, bad.h); repileFolds += s.folds - b2 }
      const h = s.pos(ref)
      if (!s.straight(s.site(ref))) continue        // already creased by an earlier fold of this phase
      // "mountain-fold": the sense that turns the larger number of wrong-or-'+' sites into mountains
      const score = sense => { let c = 0; for (const v of s.crossings(h)) if (s.isSite(v)) { const i = v - s.pad, fwd = s.x[v - 1] < s.x[v]; if (needs(i) && (fwd ? sense : (sense === 'M' ? 'V' : 'M')) === 'M') c++ } return c }
      const sense = score('M') > score('V') ? 'M' : score('M') < score('V') ? 'V' : greedySense(s, h)
      const r = s.fold(h, { side: 'L', count: 'all', sense })
      if (!r.ok) return fail(name, 'fix', r, h)
      fixFolds++
      if (reading === 'rewind') s.unfold(1)
    }
    s.unfoldAll()
    flagged = new Set([...edges].filter(i => true))
    // sites fixed in this phase are no longer flagged unless they were pile edges
    rep.phases.push({ name, pile, pileFolds, fixes: fixFolds, repileFolds, wrongAfter: s.wrong(), string: n <= 127 ? s.string().replace(/./g, (c, j) => flagged.has(j + 1) ? '+' : c) : undefined })
    return null
  }
  // Step 0: halve to width 4, then fold the three inner positions
  { const hs = []; let a = 0, b = n + 1; while (b - a > 4) { const h = (a + b) / 2; hs.push(h); a = h }
    const f = phase('step0', hs); if (f) return f }
  // Steps 1..: pile at middles of the longest clean mountain runs, nearest the centre of the folded paper first
  for (let step = 1; ; step++) {
    // runs of trusted mountains in the flat strip
    const runs = []; let st = null
    for (let i = 1; i <= n + 1; i++) { const good = i <= n && !needs(i); if (good && st === null) st = i; if (!good && st !== null) { runs.push([st, i - 1]); st = null } }
    if (!runs.length) break
    const L = Math.max(...runs.map(([a, b]) => b - a + 1))
    const mids = runs.filter(([a, b]) => b - a + 1 === L && (b - a) % 2 === 0).map(([a, b]) => (a + b) / 2)
    if (mids.length < 2) break                     // one cluster left: the paper's last phase folds it flat
    const w = mids[1] - mids[0]
    const midSet = new Set(mids)
    const picks = []
    for (let t = 0; t < k + 2; t++) picks.push(() => {
      const [lo, hi] = s.extent(); if (hi - lo <= w) return null
      const c = (lo + hi) / 2; let best = null
      for (const m of midSet) { const v = s.site(m); if (!s.straight(v)) continue; const p = s.x[v]; if (p <= lo || p >= hi) continue; if (best === null || Math.abs(p - c) < Math.abs(best - c) || (Math.abs(p - c) === Math.abs(best - c) && p > best)) best = p }
      return best
    })
    const f = phase('step' + step, picks); if (f) return f
    if (step > k) break
  }
  // whatever is left is folded one crease at a time on the flat strip
  let singles = 0
  for (let i = 1; i <= n; i++) if (s.mark[i] !== 'M') { const r = s.fold(i, { side: 'L', count: 'all', sense: 'M' }); if (!r.ok) return fail('final', 'single', r, i); singles++; s.unfoldAll() }
  rep.finalSingles = singles
  rep.allMountain = s.wrong() === 0
  rep.totalFolds = s.folds
  rep.paperFormula = k * (k - 2) + (k - 2) * (k - 1) / 2 - 2
  rep.threeHalvesLgSq = +(1.5 * lg(n) ** 2).toFixed(1)
  return rep
}

// ---------- run ----------
const kmax = Number(process.argv[2] ?? 7)
console.log('# Lemma 1, n = 1..64')
const L1 = {}
for (const model of ['A', 'B', 'C']) for (const variant of ['zigzag', 'zigzag-some', 'no-zigzag', 'centred']) {
  if (variant === 'zigzag-some' && model !== 'C') continue
  const rows = []; for (let n = 1; n <= 64; n++) rows.push(lemma1(n, model, variant))
  const legal = rows.filter(r => r.legal), good = legal.filter(r => r.allBent && r.folds <= r.bound)
  const firstBad = rows.find(r => !r.legal || !r.allBent)
  say({ lemma: 1, model, variant, legalFor: legal.map(r => r.n).join(','), allBentWithinBound: good.length, of: 64, overBound: legal.filter(r => r.allBent && r.folds > r.bound).map(r => r.n), legalButNotAllBent: legal.filter(r => !r.allBent).map(r => r.n).join(','), firstFailure: firstBad ?? null, layerErrors: legal.filter(r => r.layerCheck).length })
}
console.log('# Theorem 1')
for (let k = 4; k <= kmax; k++) for (const model of ['A', 'B']) for (const [reading, order] of [['seq', 'asc'], ['seq', 'desc'], ['seq', 'inside-out'], ['seq', 'outside-in'], ['rewind', 'asc'], ['repile', 'asc']]) {
  const r = theorem1(k, model, reading, order)
  say({ theorem: 1, k, n: r.n, model, reading, order, legal: r.legal, allMountain: r.allMountain ?? false, totalFolds: r.totalFolds ?? null, paperFormula: k * (k - 2) + (k - 2) * (k - 1) / 2 - 2, finalSingles: r.finalSingles ?? null, failure: r.failure ?? null, phases: r.phases.map(p => `${p.name}: pile ${p.pileFolds}${p.repileFolds ? '+' + p.repileFolds : ''}, fixes ${p.fixes}, wrong after ${p.wrongAfter}${k <= 5 ? ', pile ' + p.pile + ', strip ' + p.string : ''}`) })
}
