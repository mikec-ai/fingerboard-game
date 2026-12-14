// Model C (some-layers folds: the top j crossings swing up as a valley, or the bottom j
// swing down as a mountain; j = all is allowed) with complete unfolds between phases.
// Exhaustive enumeration of phases by depth-first search over the layered simulator, then
// Dijkstra over masks of correct sites.  node copt.mjs rays|finite nmax [depthCap]
// Also reports the largest (correct - wrong) over all phases: the pairing lemma of model A
// would force this to be at most 1.
import { Strip } from './sim.mjs'
const rays = process.argv[2] !== 'finite', nmax = Number(process.argv[3] ?? 6)
const optA = [0, 1, 2, 3, 4, 5, 6, 6, 7, 8, 9, 9, 10, 10, 11, 11]
const pop = m => { let c = 0; for (; m; m &= m - 1) c++; return c }
for (let n = 1; n <= nmax; n++) {
  const cap = Number(process.argv[4] ?? Math.max(1, optA[n] - 1))  // a phase as long as the model-A optimum cannot be part of anything cheaper
  const eff = new Map()                                  // good|bad -> min cost
  let phases = 0, best = { imb: -9 }, perFoldImb = 0, capOK = true
  const seen = new Set()
  const s = new Strip(n, { rays })
  ;(function grow(depth, good, bad, trail) {
    if (depth === cap) return
    const key = s.x.join(',') + '|' + [...s.lay].sort((a, b) => a[0] - b[0]).map(([k, l]) => l.length > 1 ? k + ':' + l.join('.') : '').join(';') + '|' + good + '|' + bad + '|' + depth
    if (seen.has(key)) return; seen.add(key)
    const hs = new Set(); for (let i = 1; i <= n; i++) if (s.straight(s.site(i))) hs.add(s.pos(i))
    for (const h of hs) {
      const nc = s.crossings(h).length
      for (const side of ['L', 'R']) for (const dir of ['up', 'down']) for (const count of ['all', ...Array.from({ length: nc - 1 }, (_, j) => j + 1)]) {
        const d = s.fold(h, { side, dir, count, dry: true }); if (!d.ok) continue
        let g = good, b = bad, u = 0, dn = 0
        for (const [i, m] of d.chosen) { const bit = 1 << (i - 1); if (m === 'M') { g |= bit; b &= ~bit; u++ } else { b |= bit; g &= ~bit; dn++ } }
        perFoldImb = Math.max(perFoldImb, Math.abs(u - dn)); if (u + dn > 2 ** depth) capOK = false
        const saveMark = s.mark.slice()
        s.fold(h, { side, dir, count }); phases++
        const e = g * 65536 + b; if (!eff.has(e) || eff.get(e) > depth + 1) eff.set(e, depth + 1)
        const imb = pop(g) - pop(b); if (imb > best.imb) best = { imb, folds: depth + 1, trail: [...trail, { h, side, dir, count, wrote: d.chosen.map(([i, m]) => i + m).join(' ') }] }
        grow(depth + 1, g, b, [...trail, { h, side, dir, count, wrote: d.chosen.map(([i, m]) => i + m).join(' ') }])
        s.unfold(1); s.mark = saveMark; s.folds--; s.log.pop()
      }
    }
  })(0, 0, 0, [])
  const full = 2 ** n - 1, dist = new Int32Array(full + 1).fill(1e9); dist[0] = 0
  const E = [...eff].map(([e, k]) => [Math.floor(e / 65536), e % 65536, k])
  const buckets = [[0]]
  for (let c = 0; c < buckets.length && dist[full] > c; c++) for (const m of buckets[c] ?? []) { if (dist[m] !== c) continue; for (const [g, b, k] of E) { const nm = (m | g) & ~b; if (c + k < dist[nm]) { dist[nm] = c + k; (buckets[c + k] ??= []).push(nm) } } }
  console.log(JSON.stringify({ model: 'C', ends: rays ? 'rays' : 'finite', n, optimum: dist[full], optimumA: optA[n], depthCap: cap, phasesExplored: phases, effects: E.length, maxCorrectMinusWrong: best.imb, inFolds: best.folds, example: n <= 5 ? best.trail : undefined, perFoldImbalance: perFoldImb, foldCapacityHolds: capOK }))
}
