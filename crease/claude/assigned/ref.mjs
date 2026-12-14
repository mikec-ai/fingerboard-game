// Independent references written from BRIEF.md only (no code shared with crease/lab).
// 1. geometric(): BFS over folded states of the physical model (vertex coordinates).
// 2. cubic(): interval DP trying EVERY hinge on both sides (no dominance assumed).
// 3. conflictFree(): min over pairs of one-sided chains with no mutual conflict (Lemma C).

// --- 1. geometric oracle. signs: string over M,V; gaps: positive ints (default unit).
export function geometric(signs, gaps) {
  const N = signs.length + 1
  gaps ??= Array(N).fill(1)
  const pos0 = [0]
  for (const g of gaps) pos0.push(pos0.at(-1) + g)
  const sg = [...signs].map(c => c === 'M' ? 1 : -1) // mark i (1..N-1) -> sg[i-1]
  const canon = p => {
    const lo = Math.min(...p), hi = Math.max(...p)
    const a = p.map(x => x - lo).join(','), b = p.map(x => hi - x).join(',')
    return a < b ? a : b
  }
  const straight = (p, i) => (p[i] - p[i-1] > 0) === (p[i+1] - p[i] > 0)
  const finished = p => { for (let i = 1; i < N; i++) if (straight(p, i)) return false; return true }
  let layer = [pos0], seen = new Set([canon(pos0)]), depth = 0
  while (layer.length) {
    const next = []
    for (const p of layer) {
      if (finished(p)) return depth
      const hs = new Set()
      for (let i = 1; i < N; i++) if (straight(p, i)) hs.add(p[i])
      for (const h of hs) {
        let ok = true
        for (let i = 0; i < N && ok; i++) // no panel interior across h
          if (Math.min(p[i], p[i+1]) < h && h < Math.max(p[i], p[i+1])) ok = false
        if (!ok) continue
        let sense = 0
        for (let i = 1; i < N && ok; i++) if (p[i] === h && straight(p, i)) {
          const want = sg[i-1] * (p[i+1] > p[i] ? 1 : -1)
          if (sense && sense !== want) ok = false
          sense = want
        }
        if (!ok) continue
        const q = p.map(x => x < h ? 2*h - x : x)
        const key = canon(q)
        if (!seen.has(key)) { seen.add(key); next.push(q) }
      }
    }
    layer = next; depth++
  }
  return Infinity
}

// --- radius straight from the definition: rad[h] = max k<=min(h,N-h), s[h-j]!=s[h+j], 1<=j<k
export function radii(s) {
  const n = s.length, N = n + 1, rad = new Int32Array(N + 1)
  for (let h = 1; h <= n; h++) {
    let k = 1
    while (k < Math.min(h, N - h) && s[h-k-1] !== s[h+k-1]) k++
    rad[h] = k
  }
  return rad
}

// --- 2. cubic interval DP, every hinge. Returns the full table accessor.
export function cubic(s) {
  const n = s.length, N = n + 1, rad = radii(s)
  const F = Array.from({length: N + 1}, () => new Int32Array(N + 1))
  for (let w = 2; w <= N; w++) for (let l = 0; l + w <= N; l++) {
    const r = l + w
    let best = 1e9
    for (let h = l + 1; h < r; h++) {
      const k = Math.min(h - l, r - h)
      if (rad[h] < k) continue
      if (h - l <= r - h) best = Math.min(best, 1 + F[h][r])
      if (r - h <= h - l) best = Math.min(best, 1 + F[l][h])
    }
    F[l][r] = best
  }
  return { F, rad, opt: F[0][N] }
}

// --- 3. Lemma C: optimum = min |P_L|+|P_R| over a left chain 0=l0<..<la=p and a right chain
// N=r0>..>rb=p+1 (each jump x->h needs |h-x|<=rad[h]) such that no left jump (x->h) and right
// jump (y->h') have BOTH sizes > h'-h. Brute force over all chain pairs (small n only).
export function conflictFree(s) {
  const n = s.length, N = n + 1, rad = radii(s)
  let best = Infinity
  const lefts = Array.from({length: N + 1}, () => []) // chains ending at p: arrays of [h,d]
  const rights = Array.from({length: N + 1}, () => [])
  ;(function goL(x, chain) {
    lefts[x].push(chain)
    for (let h = x + 1; h < N; h++) if (h - x <= rad[h]) goL(h, [...chain, [h, h - x]])
  })(0, [])
  ;(function goR(y, chain) {
    rights[y].push(chain)
    for (let h = y - 1; h > 0; h--) if (y - h <= rad[h]) goR(h, [...chain, [h, y - h]])
  })(N, [])
  for (let p = 0; p < N; p++) for (const A of lefts[p]) for (const B of rights[p+1]) {
    if (A.length + B.length >= best) continue
    let ok = true
    for (const [h, d] of A) { for (const [g, e] of B) if (g - h < Math.min(d, e)) { ok = false; break } if (!ok) break }
    if (ok) best = A.length + B.length
  }
  return best
}

export function* words(n) {
  for (let m = 0; m < 2 ** n; m++) {
    let s = ''
    for (let i = 0; i < n; i++) s += (m >> i) & 1 ? 'V' : 'M'
    yield s
  }
}
export function rng(seed) { // xorshift32, deterministic
  let x = seed | 0 || 1
  return () => { x ^= x << 13; x ^= x >>> 17; x ^= x << 5; return (x >>> 0) / 2 ** 32 }
}
