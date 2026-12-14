// Infinite line, every layer at the hinge folds, REVERSE-unfold (any number of the last
// folds may be rewound for free; only folds are counted).  A "phase" here is everything
// between two flat states.  Exhaustive search over all fold/rewind sequences of a phase up
// to a cost cap, recording the final signs written (last write wins), then Dijkstra.
// Checks on every phase:  correct - wrong <= 1 (pairing survives rewinding, because the
// first fold of the phase stays in place), and distinct sites written <= 2^k - 1.
// node revopt.mjs nmax
const nmax = Number(process.argv[2] ?? 8)
const optAll = [0, 1, 2, 3, 4, 5, 6, 6, 7, 8, 9, 9, 10, 10, 11, 11]
const pop = m => { let c = 0; for (; m; m &= m - 1) c++; return c }
for (let n = 1; n <= nmax; n++) {
  const P = 2 * n + 6, len = n + 2 * P + 2, cap = Math.max(1, optAll[n] - 1)
  const eff = new Map(), seen = new Map()
  let maxImb = -9, capOK = true, nodes = 0
  const flat = Int32Array.from({ length: len }, (_, v) => v - P)
  ;(function go(stack, path, good, bad, cost) {
    const key = path.join(',') + '|' + good + '|' + bad
    if (seen.has(key) && seen.get(key) <= cost) return
    seen.set(key, cost); nodes++
    if (cost > 0) {
      const e = good * 65536 + bad; if (!eff.has(e) || eff.get(e) > cost) eff.set(e, cost)
      maxImb = Math.max(maxImb, pop(good) - pop(bad)); if (pop(good | bad) > 2 ** cost - 1) capOK = false
    }
    const x = stack[stack.length - 1]
    if (stack.length > 2) go(stack.slice(0, -1), path.slice(0, -1), good, bad, cost)   // rewind one fold (never the first: that ends the phase)
    if (cost === cap) return
    const hs = new Set(); for (let i = 1; i <= n; i++) if (x[P + i - 1] !== x[P + i + 1]) hs.add(x[P + i])
    for (const h of hs) {
      let up = 0, dn = 0, legal = true
      for (let v = 0; v < len && legal; v++) if (x[v] === h) { if (v === 0 || v === len - 1) { legal = false; break } if (x[v - 1] === x[v + 1]) continue; const i = v - P; if (i < 1 || i > n) legal = false; else if (x[v - 1] < h) up |= 1 << (i - 1); else dn |= 1 << (i - 1) }
      if (!legal) continue
      const y = x.map(v => v > h ? 2 * h - v : v)
      for (const [g, b] of [[up, dn], [dn, up]]) go([...stack, y], [...path, h], (good | g) & ~b, (bad | b) & ~g, cost + 1)
    }
  })([flat], [], 0, 0, 0)
  const full = 2 ** n - 1, dist = new Int32Array(full + 1).fill(1e9); dist[0] = 0
  const E = [...eff].map(([e, k]) => [Math.floor(e / 65536), e % 65536, k]), buckets = [[0]]
  for (let c = 0; c < buckets.length && dist[full] > c; c++) for (const m of buckets[c] ?? []) { if (dist[m] !== c) continue; for (const [g, b, k] of E) { const nm = (m | g) & ~b; if (c + k < dist[nm]) { dist[nm] = c + k; (buckets[c + k] ??= []).push(nm) } } }
  console.log(JSON.stringify({ model: 'A', unfold: 'reverse', n, optimum: Math.min(dist[full], optAll[n]), optimumAllUnfold: optAll[n], costCap: cap, searchNodes: nodes, effects: E.length, maxCorrectMinusWrong: maxImb, writtenAtMost2kMinus1: capOK }))
}
