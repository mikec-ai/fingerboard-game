// Family for Theorem R: paperfolding pattern D_k with j alternating blocks of
// lengths 8,16,...,8j inserted at evenly spread positions.
// (1) all-layers optimum computed exactly (allFast) vs the proved lower bound
//     sum_i ceil(log2((g_i+9)/12)) and vs the some-layers upper bound k + sum L_i.
// (2) the per-fold lemma is checked on EVERY interval and EVERY allowable fold.
import { allFast } from './allfast.mjs'
const comp = p => [...p].map(c => c === 'M' ? 'V' : 'M').join('')
const rev = p => [...p].reverse().join('')
export const dragon = k => { let D = ''; for (let i = 0; i < k; i++) D = D + 'V' + comp(rev(D)); return D }
export function family(k, j) {
  const D = dragon(k), n = D.length
  let q = '', gapId = [], prev = 0
  for (let i = 1; i <= j; i++) {
    const at = Math.floor(i * n / (j + 1))
    q += D.slice(prev, at); while (gapId.length < q.length) gapId.push(i - 1)
    q += 'MV'.repeat(4 * i); while (gapId.length < q.length) gapId.push(-1)
    prev = at
  }
  q += D.slice(prev); while (gapId.length < q.length) gapId.push(j)
  return { q, gapId }
}
function gaps(gapId, j, l, r) { const g = new Array(j + 1).fill(0); for (let t = l; t <= r; t++) if (gapId[t] >= 0) g[gapId[t]]++; return g }
function checkLemma(k, j) {
  const { q, gapId } = family(k, j), N = q.length
  const a = Int8Array.from(q, ch => (ch === 'V' ? 1 : -1))
  const rad = new Int32Array(N)
  for (let c = 0; c < N; c++) { let d = 0; while (c - d - 1 >= 0 && c + d + 1 < N && a[c - d - 1] === -a[c + d + 1]) d++; rad[c] = d }
  // prefix counts per gap
  const pre = [...Array(j + 1)].map(() => new Int32Array(N + 1))
  for (let t = 0; t < N; t++) for (let i = 0; i <= j; i++) pre[i][t + 1] = pre[i][t] + (gapId[t] === i ? 1 : 0)
  const cnt = (i, l, r) => (r < l ? 0 : pre[i][r + 1] - pre[i][l])
  let folds = 0, bad = 0, worst = Infinity
  for (let l = 0; l < N; l++) for (let r = l; r < N; r++) for (let c = l; c <= r; c++) {
    const m = Math.min(c - l, r - c); if (rad[c] < m) continue
    const [l2, r2] = c - l <= r - c ? [c + 1, r] : [l, c - 1]
    if (c - l === r - c && false) continue
    folds++
    let main = 0, side = 0, ok = true
    for (let i = 0; i <= j; i++) {
      const g = cnt(i, l, r), g2 = cnt(i, l2, r2)
      if (g2 === g) continue
      if (g <= 3) side++; else if (2 * g2 + 9 >= g) { main++; worst = Math.min(worst, 2 * g2 + 9 - g) } else ok = false
    }
    if (!ok || main > 1) bad++
  }
  return { N, folds, bad, worst }
}
if (process.argv[1].endsWith('ratio.mjs')) {
  for (const [k, j] of [[6, 2], [7, 3], [8, 3], [9, 4]]) { const r = checkLemma(k, j); console.log(`per-fold lemma, k=${k} j=${j} (N=${r.N}): ${r.folds} allowable (interval,fold) pairs checked, violations ${r.bad}, least slack ${r.worst}`) }
  for (const [k, j] of [[8, 1], [12, 2], [16, 2], [16, 3], [18, 2], [18, 4], [36, 3], [64, 4], [144, 6], [400, 10]]) {
    if (k > 18) { const n = 2 ** k - 1, g = Math.floor(n / (j + 1)) - 1, lb = (j + 1) * Math.ceil(Math.log2((g + 9) / 12)), ub = k + 4 * j * (j + 1); console.log(`k=${k} j=${j} (not constructed): proved lower bound>=${lb}  some-layers<=${ub}  ratio>=${(lb / ub).toFixed(2)}`); continue }
    const { q, gapId } = family(k, j)
    const g = gaps(gapId, j, 0, q.length - 1)
    const lb = g.reduce((s, x) => s + Math.max(0, Math.ceil(Math.log2((x + 9) / 12))), 0)
    const ub = k + 4 * j * (j + 1)
    const all = q.length <= 300000 ? allFast(q) : NaN
    console.log(`k=${k} j=${j} N=${q.length}: all-layers exact=${all}  proved lower bound=${lb}  some-layers<=${ub}  ratio>=${(all / ub).toFixed(2)} (from bound ${(lb / ub).toFixed(2)})`)
    if (all < lb) console.log('  LOWER BOUND VIOLATED')
  }
}
