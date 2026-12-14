// Failed NP-hardness gadget (Partition -> "is the optimum < n?"), machine-checked.
// Strip: e0 | G0  a_1  G  a_2 ... a_m  G | K2 | e1, creases V V M V M ... (alternating from
// crease 2), all lengths odd, G > sum a_i, G0 > everything but K2, K2 = G0 + m*G.
// By the alternation lemma plus parity, the ONLY pair of creases that can ever be
// folded simultaneously is (first, last), and they can coincide iff the a_i can be
// signed to sum to zero.  The position-only relaxation sees exactly this.  But the
// real model does not: see the report (loop rigidity).
import { makeStrip, minFolds } from './sim.mjs'
function instance(a) {
  const m = a.length, S = a.reduce((x, y) => x + y, 0)
  let G = S + 1; if (G % 2 === 0) G++
  let G0 = S + m * G + 1; if (G0 % 2 === 0) G0++
  const L = [1, G0]; for (let i = 0; i < m; i++) { L.push(a[i]); if (i < m - 1) L.push(G) }
  L.push(G); L.push(G0 + m * G); L.push(1)
  const n = L.length - 1
  const p = [...Array(n)].map((_, i) => (i === 0 ? 'V' : (i + 1) % 2 === 0 ? 'V' : 'M')).join('')
  return { p, L, n }
}
for (const a of [[3, 3], [3, 5], [1, 3, 5, 7], [1, 3, 5, 11], [3, 5, 9, 11], [1, 1, 3, 7]]) {
  const { p, L, n } = instance(a), s = makeStrip(p, L)
  let bal = false; for (let mask = 0; mask < (1 << a.length); mask++) if (a.reduce((t, v, i) => t + ((mask >> i) & 1 ? v : -v), 0) === 0) bal = true
  const some = minFolds(s).min, pos = minFolds(s, { model: 'pos' }).min
  console.log(`a=[${a}] balanced=${bal} n=${n} pattern ${p} lengths ${L.join(',')}: position-only optimum ${pos}, true some-layers optimum ${some}`)
}
