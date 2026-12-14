// Direct exhaustive tests of the statements in PROOF.md against the cubic table, with every
// object computed naively from its definition. usage: node check_theorems.mjs [maxMarks=13]
import { cubic, words } from './ref.mjs'
const max = +(process.argv[2] ?? 13)
let cnt = { words: 0, thmA: 0, lemma5: 0, lemma6: 0, density: 0, lemma8max: 0 }
for (let n = 1; n <= max; n++) for (const s of words(n)) {
  const { F, rad } = cubic(s), N = n + 1
  rad[N] = N
  const legalL = (l, r, h) => h - l <= rad[h] && h - l <= r - h
  const legalR = (l, r, h) => r - h <= rad[h] && r - h <= h - l
  const hL = (l, r) => { for (let h = r - 1; h > l; h--) if (legalL(l, r, h)) return h }
  const hR = (l, r) => { for (let h = l + 1; h < r; h++) if (legalR(l, r, h)) return h }
  // density (Lemma 4)
  for (let a = 1; a <= n; a++) for (let b = a + 1; b <= n; b++) for (let c = b + 1; c <= n; c++) {
    const t = Math.min(rad[a], rad[b], rad[c]); if (c - a < t) throw Error('density ' + s); cnt.density++ }
  const Q = Array.from({ length: N + 1 }, () => new Int32Array(N + 1))
  for (let w = 2; w <= N; w++) for (let l = 0; l + w <= N; l++) {
    const r = l + w, y = hR(l, r), e = r - y
    let crit = false
    if (y - l === 1) Q[l][r] = 1
    else { const c = hL(l, y); crit = c > y - e; Q[l][r] = 1 + (crit ? F[l][y] : Q[l][y])
      if (crit) { if (!(y - l < 2 * rad[y])) throw Error('Lemma 5 ' + s); cnt.lemma5++ } }
    if (Q[l][r] < F[l][r] || F[l][r] !== Math.min(1 + F[hL(l, r)][r], Q[l][r])) throw Error('Theorem A ' + s + ' ' + l + ' ' + r)
    cnt.thmA++
  }
  // Lemma 6: W_b by definition, all class-b pairs
  const inS = (l, r) => r === N || r - l < 4 * rad[r]
  const Wc = new Map()
  for (let b = 1; 2 * b <= N; b *= 2) {
    const g = y => { for (let h = 1; h < y; h++) if (rad[h] <= b && y - h <= rad[h]) return h; return -1 }
    let sumDest = 0; const dest = new Set(); for (let y = 1; y <= N; y++) if (g(y) > 0) dest.add(g(y))
    for (const u of dest) sumDest += rad[u]
    cnt.lemma8max = Math.max(cnt.lemma8max, sumDest / N)
    for (let w = 2 * b; w < 4 * b && w <= N; w++) for (let l = 0; l + w <= N; l++) {
      const y = l + w; let best = Infinity
      const chain = [y]; while (g(chain.at(-1)) > 0 && chain.at(-1) - l >= 2 * b) chain.push(g(chain.at(-1)))
      for (let i = 0; i < chain.length; i++) { // (E)
        const u = chain[i]
        if (u - l < 2 * b) { best = Math.min(best, i + (inS(l, u) ? F[l][u] : Wc.get(b / 2 + ',' + l + ',' + u))); break } }
      for (let h = l + 1; h < y; h++) if (rad[h] > b) { // (H_h)
        const th = Math.min(h + rad[h], 2 * h - l), i = chain.findIndex(u => u <= th)
        if (i >= 0 && chain[i] > h && chain[i] - l >= 2 * b) best = Math.min(best, i + 1 + F[l][h]) }
      if (!(F[l][y] <= best && best <= Q[l][y])) throw Error(`Lemma 6 ${s} b=${b} ${l} ${y}: ${F[l][y]} ${best} ${Q[l][y]}`)
      Wc.set(b + ',' + l + ',' + y, best); cnt.lemma6++
    }
  }
  cnt.words++
}
console.log(JSON.stringify({ maxMarks: max, ...cnt, result: 'Theorem A, Lemmas 4,5,6 hold on every interval of every word' }))
