// Upper bounds on the infinite line with every layer at the hinge folding (model A).
// node algoA.mjs [kmax=12]
//
// The paper's Theorem 1 piles blocks by folding at the middles of mountain runs, which are
// never aligned with the ends of the strip; on the infinite line the second such fold
// creases a ray.  The repair used here: every pile is taken over a WINDOW of whole blocks
// that lies inside the strip and is symmetric about its first hinge, so the rays stay
// outside it.  Blocks outside the window are simply skipped in that step ("stale") and all
// creases still wrong at the end are folded one at a time.
//
// Step s works with blocks of width w.  Closed points c_j = u + 2jw.  The window is
// [c_a - w, c_b + w].  Piling: fold at the window centre, fold off the remainder so that a
// power of two of blocks is left, halve towards the rays.  The pile then occupies
// [R - w, R] with R = c_b + w, every block [c_j, c_j + w] lies on it forwards and every
// block [c_j - w, c_j] backwards.  A single fold at R - w + z gives a mountain to c_j + z
// and a valley to c_j - z for all j at once.
//
// Two programs are produced and replayed by an independent checker:
//   reverse  each fix fold is rewound before the next (reverse-unfold model): O(lg^2 n)
//   all      only complete unfolds; fixes that cannot share a pile get a pile each: O(lg^3 n)
const lg = Math.log2

// ---------- the program generator (pure arithmetic, no simulation) ----------
function pileHinges(c0, J, w) { // window [c0 - w, c0 + (2J-1) w]; returns hinges, all moving the left side
  const centre = c0 - w + J * w, hs = [centre]
  let q = 1; while (2 * q <= J) q *= 2
  const r = J - q
  let a = centre
  if (r > 0) { a = centre + r * w; hs.push(a) }
  let b = centre + J * w
  while (b - a > w) { const h = (a + b) / 2; hs.push(h); a = h }
  return { hs, R: b }
}
function clusterOffsets(s, w) { // positions in a forward block that the step must turn into mountains
  if (s === 0) return [1, 2, 3]
  const z = [w / 2]; for (let t = 1; t < w / 2 && t <= w / 4; t *= 2) z.push(w / 2 - t, w / 2 + t)
  return z.sort((a, b) => a - b)
}
function batches(zs) { // maximal runs with non-decreasing gaps measured from the closed end: no flap ever covers a later hinge
  const left = [...zs], out = []
  while (left.length) { const b = [left.shift()]; let gap = b[0]; for (let i = 0; i < left.length;) { if (left[i] - b[b.length - 1] >= gap) { gap = left[i] - b[b.length - 1]; b.push(left.splice(i, 1)[0]) } else i++ } out.push(b) }
  return out
}
function build(k, mode) {
  const n = 2 ** k - 1, prog = [], steps = []
  const fold = h => prog.push(['fold', h, 'M']), unfold = c => prog.push(['unfold', c])
  let u = 4, w = 4                                        // step 0: closed points 4 + 8j, blocks of width 4
  for (let s = 0; 2 * w <= n + 1; s++) {
    // closed points c = u + 2jw with c - w >= 0 and c + w <= n + 1; try both classes, keep the larger window
    const opts = [u, u + w].map(base => { let c0 = base % (2 * w); while (c0 - w < 0) c0 += 2 * w; const J = Math.floor((n + 1 - w - c0) / (2 * w)) + 1; return { c0, J } }).filter(o => o.J >= 1)
    if (!opts.length) break
    const { c0, J } = opts.sort((a, b) => b.J - a.J)[0]
    const { hs, R } = pileHinges(c0, J, w)
    const zs = clusterOffsets(s, w)
    let piles = 0
    if (mode === 'reverse') {
      hs.forEach(fold); piles = 1
      for (const z of zs) { fold(R - w + z); unfold(1) }
      unfold(hs.length)
    } else {
      for (const b of batches(zs)) { hs.forEach(fold); piles++; for (const z of b) fold(R - w + z); unfold(hs.length + b.length) }
    }
    steps.push({ s, w, copies: J, pileFolds: hs.length, piles, fixes: zs.length })
    u = c0 + w / 2; w *= 2                                 // new lattice: middles of the blocks just fixed
  }
  return { n, prog, steps }
}

// ---------- independent checker ----------
// Material vertices -P..n+1+P with P = 2n+6 (rigid pads standing in for the rays: they are
// longer than the n+1 real panels, so a pad end can never reach a hinge that carries a
// site).  A fold reflects everything left of the hinge.  Every straight vertex at the hinge
// must be a site, otherwise the program is rejected.  mode 'all' rejects partial unfolds.
function check(n, prog, mode) {
  const P = 2 * n + 6, len = n + 2 * P + 2
  let x = new Int32Array(len); for (let v = 0; v < len; v++) x[v] = v - P
  const mark = new Int8Array(n + 2), stack = []
  let folds = 0, maxDepth = 0, phases = 0
  for (const op of prog) {
    if (op[0] === 'unfold') {
      if (op[1] > stack.length) return { ok: false, why: 'unfold below flat' }
      if (mode === 'all' && op[1] !== stack.length) return { ok: false, why: 'partial unfold in the all-unfold model' }
      for (let i = 0; i < op[1]; i++) x = stack.pop()
      continue
    }
    const h = op[1], up = op[2] === 'M'
    let wrote = 0
    for (let v = 0; v < len; v++) if (x[v] === h) {
      if (v === 0 || v === len - 1) return { ok: false, why: 'pad end at hinge' }
      if (x[v - 1] === x[v + 1]) continue
      const i = v - P
      if (i < 1 || i > n) return { ok: false, why: `fold ${folds + 1} at ${h} creases material point ${i}, not a site` }
      mark[i] = (x[v - 1] < h) === up ? 1 : -1; wrote++
    }
    if (!wrote) return { ok: false, why: `fold ${folds + 1} at ${h} creases nothing` }
    if (!stack.length) phases++
    stack.push(x); const y = new Int32Array(len)
    for (let v = 0; v < len; v++) y[v] = x[v] < h ? 2 * h - x[v] : x[v]
    x = y; folds++; maxDepth = Math.max(maxDepth, stack.length)
  }
  if (stack.length) return { ok: false, why: 'not unfolded at the end' }
  let wrong = []; for (let i = 1; i <= n; i++) if (mark[i] !== 1) wrong.push(i)
  return { ok: true, folds, wrong, maxDepth, phases }
}

const kmax = Number(process.argv[2] ?? 12)
for (const mode of ['reverse', 'all']) for (let k = 3; k <= kmax; k++) {
  const { n, prog, steps } = build(k, mode)
  const first = check(n, prog, mode)
  if (!first.ok) { console.log(JSON.stringify({ model: 'A', unfold: mode, k, n, legal: false, why: first.why })); continue }
  // every crease still wrong is folded alone on the flat line (always legal: nothing else is at the hinge)
  const full = prog.concat(first.wrong.flatMap(i => [['fold', i, 'M'], ['unfold', 1]]))
  const res = check(n, full, mode)
  const phi = (() => { let t = 0; for (let i = 1; i <= n; i++) { const b = Math.floor(lg(i)); t += (b + 1) / 2 ** b } return t })()
  console.log(JSON.stringify({ model: 'A', unfold: mode, k, n, legal: res.ok, allMountain: res.ok && res.wrong.length === 0, folds: res.folds, lowerBound: k * (k + 1) / 2, ratioToLgSq: +(res.folds / k ** 2).toFixed(3), ratioToLgCubed: +(res.folds / k ** 3).toFixed(3), staleSingles: first.wrong.length, structuredFolds: first.folds, phases: res.phases, why: res.why, steps: k <= 6 ? steps : undefined }))
}
