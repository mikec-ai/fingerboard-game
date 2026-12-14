// Deep-recursion lower bound B(w) <= opt(w)  (REPORT.md, Proposition 6).
// Call a turn "pin-legal" when no two ORIGINAL pins at mirrored positions are
// equal (transfers are ignored).  Every legal turn is pin-legal.  Define
//   B(I) = 1 + min( B(I restricted to [cL,r]), B(I restricted to [l,cR]) )
// where cL / cR is the deepest pin-legal hinge whose left / right side moves and
// "restricted" keeps only the original pins.  Soundness (induction on width):
// a real optimal first turn at c (left side moving, say) has c <= cL, its child
// has at least the pins of w restricted to [c,r] (pin monotonicity), and [cL,r]
// is a sub-interval of [c,r] (restriction lemma), so
//   opt(I) >= 1 + opt(I|[cL,r]) >= 1 + B(I|[cL,r]).
// B is exact on fully pinned words.  NOTE: B is NOT the optimum of a relaxed
// game and is not monotone under restriction (B(M^a ?^a) < B(M^a)); therefore
// boundWithRuns also takes the maximum over maximal '?'-free factors.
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

export function boundWithRuns(s) {
  let best = relaxBound(s)
  if (s.includes('?')) for (const f of s.split('?')) if (f.length > best) { const v = relaxBound(f); if (v > best) best = v }
  return best
}
