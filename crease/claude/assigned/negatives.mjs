// Dead ends, kept as findings. (a) F is not Monge. (b) The decoupled lower bound
// LB = min_p dL(0->p) + dR(N->p+1) (ignoring room) is not tight; report max gap and examples.
import { cubic, words } from './ref.mjs'
let pos = 0, neg = 0, maxGap = 0, arg = '', tight = 0, total = 0
const gapBy = {}
for (let n = 1; n <= 16; n++) { let g = 0, a = ''
  for (const s of words(n)) {
    const { F, rad, opt } = cubic(s), N = n + 1
    if (n <= 12) for (let l = 0; l < N; l++) for (let r = l + 2; r < N; r++) { const d = F[l][r] + F[l+1][r+1] - F[l+1][r] - F[l][r+1]; if (d > 0) pos++; if (d < 0) neg++ }
    const dL = new Int32Array(N + 1).fill(1e9), dR = new Int32Array(N + 1).fill(1e9)
    dL[0] = 0; for (let h = 1; h < N; h++) for (let x = Math.max(0, h - rad[h]); x < h; x++) dL[h] = Math.min(dL[h], dL[x] + 1)
    dR[N] = 0; for (let h = N - 1; h > 0; h--) for (let y = Math.min(N, h + rad[h]); y > h; y--) dR[h] = Math.min(dR[h], dR[y] + 1)
    let lb = 1e9; for (let p = 0; p < N; p++) lb = Math.min(lb, dL[p] + dR[p + 1])
    total++; if (lb === opt) tight++
    if (opt - lb > g) { g = opt - lb; a = s }
  }
  gapBy[n] = [g, a]; if (g > maxGap) { maxGap = g; arg = a } }
console.log(JSON.stringify({ mongeViolations: { positive: pos, negative: neg, through: 12 }, decoupled: { through: 16, tightFraction: +(tight / total).toFixed(4), maxGap, arg, gapBy } }))
