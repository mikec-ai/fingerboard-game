// Independent tools for the mixed-sign shortest-program problem on UNIT strips.
// Nothing here imports Codex's solver.  Words are strings over M,V,? of length n
// (marks 1..n, N=n+1 unit panels).
export const flip = c => c === 'M' ? 'V' : c === 'V' ? 'M' : '?'

// ---------- 1. Brute force A: physical coordinates, full words ----------
// State = folded coordinates of all N+1 vertices.  A turn at world position h is
// legal iff no panel straddles h; the side not containing vertex 0's panel... we
// simply try reflecting either side (equivalent up to a global mirror) and keep
// the first panel fixed.  Straight marks at h must agree after orientation
// correction.  BFS over coordinate vectors gives the exact minimum for a fully
// signed word; the mixed optimum is the minimum over all completions.
export function bruteFull(word) {
  const n = word.length, N = n + 1
  const start = Array.from({ length: N + 1 }, (_, i) => i)
  const done = x => { for (let i = 1; i < N; i++) if ((x[i - 1] < x[i]) === (x[i] < x[i + 1])) return false; return true }
  let frontier = [start], seen = new Set([start.join()]), depth = 0
  while (frontier.length) {
    const next = []
    for (const x of frontier) {
      if (done(x)) return depth
      const hs = new Set()
      for (let i = 1; i < N; i++) if ((x[i - 1] < x[i]) === (x[i] < x[i + 1])) hs.add(x[i])
      for (const h of hs) {
        let ok = true
        for (let i = 1; i <= N && ok; i++) { const a = x[i - 1], b = x[i]; if ((a < h && h < b) || (b < h && h < a)) ok = false }
        if (!ok) continue
        // sense check: straight mark i at h, layer orientation o=+1 if x[i-1]<x[i]
        let want = 0
        for (let i = 1; i < N && ok; i++) {
          if (x[i] !== h || (x[i - 1] < x[i]) !== (x[i] < x[i + 1])) continue
          const s = (word[i - 1] === 'M' ? 1 : -1) * (x[i - 1] < x[i] ? 1 : -1)
          if (want && want !== s) ok = false
          want = s
        }
        if (!ok) continue
        // reflect the side not containing x[0] (if x[0]==h, reflect the right side)
        const y = x.map(v => ((x[0] <= h) ? v > h : v < h) ? 2 * h - v : v)
        const key = y.join()
        if (!seen.has(key)) { seen.add(key); next.push(y) }
      }
    }
    frontier = next; depth++
  }
  return Infinity
}
export function completions(word) {
  const free = []; for (let i = 0; i < word.length; i++) if (word[i] === '?') free.push(i)
  const out = []
  for (let m = 0; m < 2 ** free.length; m++) {
    const a = [...word]; free.forEach((p, b) => a[p] = (m >> b) & 1 ? 'M' : 'V'); out.push(a.join(''))
  }
  return out
}
export function bruteMixedPhysical(word) {
  let best = Infinity
  for (const w of completions(word)) best = Math.min(best, bruteFull(w))
  return best
}

// ---------- 2. Brute force B: reduced interval model, full words ----------
// T[l][r] for a full word by interval DP (all legal turns tried, no pruning).
export function fixedOpt(word) {
  const n = word.length, N = n + 1
  const s = i => word[i - 1]                      // sign of mark i
  const T = Array.from({ length: N + 1 }, () => new Int32Array(N + 1))
  for (let w = 2; w <= N; w++) for (let l = 0; l + w <= N; l++) {
    const r = l + w; let best = 1e9
    for (let c = l + 1; c < r; c++) {
      const kl = c - l, kr = r - c, k = Math.min(kl, kr)
      let ok = true
      for (let d = 1; d < k && ok; d++) if (s(c - d) === s(c + d)) ok = false
      if (!ok) continue
      if (kl <= kr) best = Math.min(best, 1 + T[c][r])
      if (kr <= kl) best = Math.min(best, 1 + T[l][c])
    }
    T[l][r] = best
  }
  return T[0][N]
}
export function bruteMixed(word) {
  let best = Infinity
  for (const w of completions(word)) best = Math.min(best, fixedOpt(w))
  return best
}

// ---------- 3. Forward projection (own implementation) ----------
// Local word s on an interval with |s|+1 panels; hinge h local 1-based;
// left=true moves the left side.  Returns child word or null.
export function child(s, h, left) {
  const m = s.length, k = left ? h : m + 1 - h
  if (left ? h > m + 1 - h : m + 1 - h > h) return null
  const out = left ? [...s.slice(h)] : [...s.slice(0, h - 1)]
  for (let d = 1; d < k; d++) {
    const c = s[h - 1 + (left ? -d : d)]
    if (c === '?') continue
    const j = left ? d - 1 : h - 1 - d
    if (out[j] === c) return null
    out[j] = flip(c)
  }
  return out.join('')
}
export function children(s) {
  const m = s.length, res = []
  for (let h = 1; h <= m; h++) for (const left of [true, false]) {
    const t = child(s, h, left); if (t !== null) res.push({ h, left, t })
  }
  return res
}
// plain memo on (l, word) without any reduction: exact, exponential
export function plainOpt(word, stats = { states: 0 }) {
  const memo = new Map()
  const go = (l, s) => {
    if (!s.length) return 0
    const key = l + '|' + s; if (memo.has(key)) return memo.get(key)
    stats.states++
    let best = Infinity
    for (const { h, left, t } of children(s)) best = Math.min(best, 1 + go(left ? l + h : l, t))
    memo.set(key, best); return best
  }
  return go(0, word)
}
// deterministic RNG
export function rng(seed) { let a = seed >>> 0; return () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296 } }
export function* allWords(n) { const a = Array(n).fill(0); const L = 'MV?'; for (let i = 0; i < 3 ** n; i++) { let x = i; for (let j = 0; j < n; j++) { a[j] = L[x % 3]; x = (x / 3) | 0 } yield a.join('') } }
