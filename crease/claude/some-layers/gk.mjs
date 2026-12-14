// Abstract potential capacity under the alternation-only constraints:
// a phase of k folds has d <= 2^(k-1) net fixes and leaves M >= max(d-k,0) errors.
const Phi = L => { if (L <= 0) return 0; const S = Math.floor(Math.log2(L)); return S * (S + 1) / 2 + (L - 2 ** S + 1) * (S + 1) / 2 ** S }
let worst = 0
for (let k = 1; k <= 24; k++) { let G = 0, arg = 0
  for (let d = 1; d <= 2 ** (k - 1); d++) { const M = Math.max(d - k, 0), g = Phi(M + d) - Phi(M); if (g > G) { G = g; arg = d } }
  worst = Math.max(worst, G / k)
  console.log(`k=${k} G=${G} at d=${arg}  G/k=${(G / k).toFixed(4)}  (ray model: ${Phi(2 ** k - 1) - Phi(2 ** (k - 1) - 1)})`) }
console.log('sup G/k over k<=24 =', worst)
