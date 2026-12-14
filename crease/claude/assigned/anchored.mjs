// "Anchored" exact solver for the fixed-sign shortest program on a unit strip.
// O(N log N) states, O(1) offline first-ancestor queries per state (union-find):
// O(N log N alpha(N)) time, O(N log N) space. Proof: PROOF.md. No code from crease/lab.
//
// Boundaries 0..N, marks 1..n=N-1, rad[h] = largest k<=min(h,N-h) with s[h-j]!=s[h+j], 1<=j<k.
// Stored exact values F(l,r):  S = {(l,r): r-l < 4 rad[r]} + {(l,N)}      ("right-anchored")
// Stored run values  W_b(l,u): T_b = exit pairs of light right-runs at scale b.
// Recurrence (Theorem A + scale lemma):  F(l,r) = min(1 + F(hL(l,r), r), W_b(l,r)).
const INF = 1 << 29
export const counters = { S: 0, T: 0, queries: 0, finds: 0, unions: 0, levelStates: [], words: 0 }
const ints = n => (counters.words += n, new Int32Array(n))

export function anchored(s, opts = {}) {
  if (typeof s !== 'string' || !/^[MV]+$/.test(s)) throw new TypeError('Expected nonempty M/V word')
  const n = s.length, N = n + 1
  const rad = ints(N + 1)
  for (let h = 1; h <= n; h++) {
    let k = 1; const m = Math.min(h, N - h)
    while (k < m && s.charCodeAt(h - k - 1) !== s.charCodeAt(h + k - 1)) k++
    rad[h] = k
  }
  rad[N] = N
  // ---- S storage
  const cap = ints(N + 1), offS = ints(N + 2)
  for (let r = 1; r <= N; r++) { cap[r] = Math.min(r, 4 * rad[r] - 1); offS[r + 1] = offS[r] + cap[r] }
  const FS = ints(offS[N + 1]), SA = ints(offS[N + 1]), SB = ints(offS[N + 1])
  counters.S += offS[N + 1]
  // ---- light maps at threshold b
  function lightR(b) { // pR[y] = smallest light centre h<y with y<=h+rad[h], else -1
    const p = ints(N + 1).fill(-1); let cut = 0
    for (let h = 1; h <= n; h++) if (rad[h] <= b) {
      const end = h + rad[h]
      for (let y = Math.max(cut, h) + 1; y <= end; y++) p[y] = h
      if (end > cut) cut = end
    }
    return p
  }
  function lightL(b) { // pL[x] = largest light centre h>x with x>=h-rad[h], else -1
    const p = ints(N + 1).fill(-1); let cut = N
    for (let h = n; h >= 1; h--) if (rad[h] <= b) {
      const start = h - rad[h]
      for (let x = Math.min(cut, h) - 1; x >= start; x--) p[x] = h
      if (start < cut) cut = start
    }
    return p
  }
  const levels = [] // per level: {b, pR, offT, WT, TA, TB}
  let pRnext = lightR(1)
  for (let b = 1, t = 0; 2 * b <= N; b *= 2, t++) {
    const pR = pRnext, pL = lightL(b)
    pRnext = lightR(2 * b)
    const depth = ints(N + 1)
    for (let y = 1; y <= N; y++) depth[y] = pR[y] < 0 ? 0 : depth[pR[y]] + 1
    const nextHeavy = ints(N + 2); nextHeavy[N] = nextHeavy[N + 1] = N
    for (let i = n; i >= 0; i--) nextHeavy[i] = (i >= 1 && rad[i] > b) ? i : nextHeavy[i + 1]
    // T_b: u destination of the light map at 2b, rad[u]<=b, widths [4b-rad[u],4b) not already in S
    const isDest = new Uint8Array(N + 1)
    for (let y = 1; y <= N; y++) if (pRnext[y] >= 0) isDest[pRnext[y]] = 1
    const offT = ints(N + 2)
    for (let u = 1; u <= n; u++) offT[u + 1] = offT[u] + (isDest[u] && rad[u] < b ? rad[u] : 0)
    const tot = offT[N]
    const WT = ints(tot), TA = ints(tot), TB = ints(tot)
    counters.T += tot
    // ---- enumerate states of this level bucketed by width
    const lo = 2 * b, hi = Math.min(4 * b - 1, N)
    const cnt = ints(hi - lo + 2)
    const forStates = f => {
      for (let r = 1; r <= N; r++) for (let w = lo, m = Math.min(hi, cap[r]); w <= m; w++) f(r - w, r, w, 0)
      for (let u = 1; u <= n; u++) if (offT[u + 1] > offT[u])
        for (let w = Math.max(4 * b - rad[u], lo), m = Math.min(hi, u); w <= m; w++) f(u - w, u, w, 1)
    }
    forStates((l, y, w) => { cnt[w - lo + 1]++ })
    for (let i = 1; i < cnt.length; i++) cnt[i] += cnt[i - 1]
    const ns = cnt[cnt.length - 1]
    counters.levelStates.push(ns)
    const stL = ints(ns), stY = ints(ns), stK = new Uint8Array(ns), fill = cnt.slice(0, -1)
    forStates((l, y, w, k) => { const i = fill[w - lo]++; stL[i] = l; stY[i] = y; stK[i] = k })
    // ---- queries: per state, exit query then one per heavy centre strictly inside
    const qStart = ints(ns + 1)
    for (let i = 0; i < ns; i++) {
      let c = 1
      for (let h = nextHeavy[stL[i] + 1]; h < stY[i]; h = nextHeavy[h + 1]) c++
      qStart[i + 1] = qStart[i] + c
    }
    const nq = qStart[ns], qNode = ints(nq), qTh = ints(nq), qAns = ints(nq)
    counters.queries += nq
    const bucket = ints(N + 2)
    for (let i = 0; i < ns; i++) {
      const l = stL[i], y = stY[i]; let q = qStart[i]
      qNode[q] = y; qTh[q] = l + 2 * b - 1; q++
      for (let h = nextHeavy[l + 1]; h < y; h = nextHeavy[h + 1], q++) { qNode[q] = y; qTh[q] = Math.min(h + rad[h], 2 * h - l) }
    }
    for (let q = 0; q < nq; q++) bucket[Math.min(qTh[q], N) + 1]++
    for (let i = 1; i <= N + 1; i++) bucket[i] += bucket[i - 1]
    const order = ints(nq), pos = bucket.slice()
    for (let q = 0; q < nq; q++) order[pos[Math.min(qTh[q], N)]++] = q
    // ---- offline first-ancestor-at-or-below-threshold by union-find (rank + compression)
    const dsu = ints(N + 2), rank = new Uint8Array(N + 2), top = ints(N + 2), DEAD = N + 1
    for (let i = 0; i <= N + 1; i++) { dsu[i] = i; top[i] = i }
    top[DEAD] = -1
    const find = x => { counters.finds++; let r = x; while (dsu[r] !== r) r = dsu[r]; while (dsu[x] !== r) { const nx = dsu[x]; dsu[x] = r; x = nx } return r }
    let qi = nq - 1
    for (let th = N; th >= 0; th--) {
      // contract node th+1 into its parent
      if (th < N) {
        const v = th + 1, a = find(v), c = find(pR[v] < 0 ? DEAD : pR[v]), keep = top[c]
        counters.unions++
        if (rank[a] < rank[c]) dsu[a] = c
        else { dsu[c] = a; if (rank[a] === rank[c]) rank[a]++; top[a] = keep }
      }
      while (qi >= 0 && Math.min(qTh[order[qi]], N) === th) { const q = order[qi--]; qAns[q] = top[find(qNode[q])] }
    }
    // ---- evaluate in increasing width
    const prev = levels[t - 1]
    for (let i = 0; i < ns; i++) {
      const l = stL[i], y = stY[i], w = y - l
      let best = INF, A = 0, B = -1, q = qStart[i]
      let u = qAns[q++]
      if (u >= 0) { // exit below width 2b after depth[y]-depth[u] light jumps
        const wu = u - l
        const x = wu <= cap[u] ? FS[offS[u] + wu - 1] : prev.WT[prev.offT[u] + wu - (2 * b - rad[u])]
        best = depth[y] - depth[u] + x; B = u
      }
      for (let h = nextHeavy[l + 1]; h < y; h = nextHeavy[h + 1]) {
        u = qAns[q++]
        if (u > h && u - l >= 2 * b) {
          const v = depth[y] - depth[u] + 1 + FS[offS[h] + h - l - 1]
          if (v < best) { best = v; A = h; B = u }
        }
      }
      if (stK[i]) { const j = offT[y] + w - (4 * b - rad[y]); WT[j] = best; TA[j] = A; TB[j] = B; continue }
      let hl = pL[l]
      for (let h = nextHeavy[l + 1]; h < y; h = nextHeavy[h + 1]) if (h - l <= rad[h] && 2 * h <= l + y && h > hl) hl = h
      const left = 1 + FS[offS[y] + y - hl - 1], j = offS[y] + w - 1
      if (left <= best) { FS[j] = left; SA[j] = hl; SB[j] = -2 } else { FS[j] = best; SA[j] = A; SB[j] = B }
    }
    levels.push({ b, pR, offT, WT, TA, TB })
  }
  const opt = FS[offS[N] + N - 1]
  if (opts.costOnly) return { cost: opt }
  // ---- reconstruction
  const moves = []
  let l = 0, r = N
  const take = (left, at) => { moves.push({ at, left, sense: s[at - 1] }); if (left) l = at; else r = at }
  while (r - l > 1) {
    const w = r - l, t = 31 - Math.clz32(w) - 1, L = levels[t]
    let A, B
    if (w <= cap[r]) { const j = offS[r] + w - 1; A = SA[j]; B = SB[j] }
    else { const j = L.offT[r] + w - (4 * L.b - rad[r]); A = L.TA[j]; B = L.TB[j] }
    if (B === -2) { take(true, A); continue }
    while (r !== B) take(false, L.pR[r])
    if (A) take(false, A)
  }
  if (moves.length !== opt) throw Error('reconstruction mismatch')
  return { moves, cost: opt }
}
