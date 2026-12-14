// String-level quantities for unit-spaced patterns.
const comp = ch => (ch === 'M' ? 'V' : 'M')
// allowable all-layers folds (Arkin et al. Lemma 4.1): result strings
export function allMoves(p) {
  const n = p.length, out = []
  for (let c = 0; c < n; c++) {          // crease index c (0-based), left side has c creases, right n-1-c
    const k = Math.min(c, n - 1 - c)
    let ok = true
    for (let d = 1; d <= k; d++) if (p[c - d] !== comp(p[c + d])) { ok = false; break }
    if (ok) out.push(c >= n - 1 - c ? p.slice(0, c) : p.slice(c + 1))
  }
  return out
}
const memoAll = new Map()
export function allLayers(p) {
  if (!p.length) return 0
  if (memoAll.has(p)) return memoAll.get(p)
  let best = Infinity
  for (const q of allMoves(p)) best = Math.min(best, 1 + allLayers(q))
  memoAll.set(p, best); return best
}
// H1: all-layers folds (cost 1) plus crimps = delete adjacent opposite pair (cost 2)
const memoH = new Map()
export function crimpAll(p) {
  if (!p.length) return 0
  if (memoH.has(p)) return memoH.get(p)
  let best = Infinity
  for (const q of allMoves(p)) best = Math.min(best, 1 + crimpAll(q))
  for (let i = 0; i + 1 < p.length; i++) if (p[i] !== p[i + 1]) best = Math.min(best, 2 + crimpAll(p.slice(0, i) + p.slice(i + 2)))
  memoH.set(p, best); return best
}
