// Transfer-free relaxation bound R(w) <= opt(w).
// Relaxed game: same intervals and turns, but a turn is illegal only when two
// ORIGINAL pins at mirrored positions are equal; nothing is transferred.
// Every real program is a relaxed program (its completion W extends the pins, so
// mirrored original pins are opposite), hence R <= opt.  In the relaxed game the
// child of a deeper same-end turn is a restriction of the shallower child, so
// only the deepest legal turn at each end matters: R(l,r)=1+min(R(cL,r),R(l,cR)).
export function relaxBound(s) {
  const n = s.length, N = n + 1
  if (n === 0) return 0
  // rad[c]: largest q such that marks c-d, c+d are not equal pins for all 1<=d<=q (within the word)
  const rad = new Int32Array(N + 1)
  for (let c = 1; c <= n; c++) {
    let d = 1
    while (c - d >= 1 && c + d <= n) { const a = s[c - d - 1]; if (a !== '?' && a === s[c + d - 1]) break; d++ }
    rad[c] = d - 1 // pairs up to d-1 are fine; if we ran off the word, d-1 = min(c-1,n-c)
  }
  const memo = new Map()
  const R = (l, r) => {
    if (r - l <= 1) return 0
    if (r - l === 2) return 1
    const k = l * (N + 1) + r; const v = memo.get(k); if (v !== undefined) return v
    let best = Infinity
    for (let c = (l + r) >> 1; c > l; c--) if (c - l - 1 <= rad[c] || c - l - 1 <= 0) { best = 1 + R(c, r); break }
    for (let c = (l + r + 1) >> 1; c < r; c++) if (r - c - 1 <= rad[c] || r - c - 1 <= 0) { best = Math.min(best, 1 + R(l, c)); break }
    memo.set(k, best); return best
  }
  return R(0, N)
}
