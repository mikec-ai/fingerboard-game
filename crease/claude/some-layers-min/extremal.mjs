// Theorem 3 (unit spacing): n folds are needed iff p_i = p_{i+2} for all i.
// Replays the explicit (n-1)-fold construction of the proof in the simulator.
import { makeStrip, initialState, apply, isFull } from './sim.mjs'
let bad = 0, cnt = 0, period2 = 0
for (let n = 3; n <= 13; n++) for (let m = 0; m < (1 << n); m++) {
  const p = [...Array(n)].map((_, i) => (m >> i) & 1 ? 'V' : 'M').join('')
  let i = 0; for (let t = 1; t + 2 <= n; t++) if (p[t - 1] !== p[t + 1]) { i = t; break }
  if (!i) { period2++; continue }
  cnt++
  const s = makeStrip(p); let st = initialState(s), used = 0
  const seq = []
  for (let c = 1; c < i; c++) seq.push([c]); for (let c = n; c > i + 2; c--) seq.push([c]); seq.push([i + 1]); seq.push([i, i + 2])
  for (const S of seq) { let nx = null; for (const sense of [1, -1]) nx = nx || apply(s, st, S, sense); if (!nx) { st = null; break } st = nx; used++ }
  if (!st || !isFull(st) || used !== n - 1) bad++
}
console.log(`(n-1)-fold construction replayed for all ${cnt} non-period-2 unit patterns with 3<=n<=13: failures ${bad}; period-2 patterns skipped: ${period2}`)
