// Exact all-layers optimum for long unit-spaced patterns.
// Uses (i) Lemma 4.1 of Arkin et al. (an allowable fold leaves the longer side)
// and (ii) monotonicity under sub-strips, so only the largest allowable centre
// in the left half and the smallest in the right half need be tried.
export function allFast(p) {
  const n = p.length
  const a = Int8Array.from(p, ch => (ch === 'V' ? 1 : -1))
  const rad = new Int32Array(n)
  for (let c = 0; c < n; c++) { let d = 0; while (c - d - 1 >= 0 && c + d + 1 < n && a[c - d - 1] === -a[c + d + 1]) d++; rad[c] = d }
  const memo = new Map()
  function cost(l, r) {               // creases l..r inclusive (0-based)
    if (l > r) return 0
    if (l === r) return 1
    const key = l * (n + 1) + r
    let v = memo.get(key); if (v !== undefined) return v
    let best = Infinity
    const mid = (l + r) / 2
    for (let c = Math.floor(mid); c >= l; c--) if (rad[c] >= c - l) { best = Math.min(best, 1 + cost(c + 1, r)); break }
    for (let c = Math.ceil(mid); c <= r; c++) if (rad[c] >= r - c) { best = Math.min(best, 1 + cost(l, c - 1)); break }
    memo.set(key, best); return best
  }
  const v = cost(0, n - 1)
  return v
}
