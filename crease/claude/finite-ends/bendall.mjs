// Lemma 1 as a statement: can all n creases be folded in one phase (no unfolding) within
// 1 + ceil(lg(n+1)) folds?  Exhaustive iterative deepening on the layered simulator.
//   A: rays, every layer   B: finite, every layer   C: rays, some-layers   C-finite
// node bendall.mjs [nmax=10]
import { Strip } from './sim.mjs'
const nmax = Number(process.argv[2] ?? 10)
function minFolds(n, rays, some, limit) {
  for (let cap = Math.ceil(Math.log2(n + 1)); cap <= limit; cap++) {
    const s = new Strip(n, { rays }), seen = new Set(); let found = false
    ;(function go(d) {
      if (found) return
      let straight = 0; const hs = new Set()
      for (let i = 1; i <= n; i++) if (s.straight(s.site(i))) { straight++; hs.add(s.pos(i)) }
      if (!straight) { found = true; return }
      if (d === cap || straight > 2 ** cap - 2 ** d) return          // capacity: fold t creases at most 2^(t-1)
      const key = d + '|' + s.x.join(',') + '|' + (some ? [...s.lay].sort((a, b) => a[0] - b[0]).map(([k, l]) => l.length > 1 ? k + ':' + l.join('.') : '').join(';') : '')
      if (seen.has(key)) return; seen.add(key)
      for (const h of hs) { const nc = s.crossings(h).length
        for (const side of ['L', 'R']) for (const dir of (some ? ['up', 'down'] : ['up'])) for (const count of ['all', ...(some ? Array.from({ length: nc - 1 }, (_, j) => j + 1) : [])]) {
          const r = s.fold(h, { side, dir, count }); if (!r.ok) continue
          go(d + 1); s.unfold(1); if (found) return } }
    })(0)
    if (found) return cap
  }
  return null
}
for (let n = 1; n <= nmax; n++) {
  const bound = 1 + Math.ceil(Math.log2(n + 1)), limit = bound + 2
  const row = { n, lemma1Bound: bound, A: minFolds(n, true, false, limit), B: minFolds(n, false, false, limit), C: minFolds(n, true, true, limit), Cfinite: minFolds(n, false, true, limit) }
  row.withinBound = Object.fromEntries(['A', 'B', 'C', 'Cfinite'].map(m => [m, row[m] !== null && row[m] <= bound]))
  console.log(JSON.stringify(row))
}
