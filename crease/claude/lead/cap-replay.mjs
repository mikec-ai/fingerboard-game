// Lead reviewer's carried-rule replay of K-capped uniform programs
// (crease/claude/ambitious/layers/capfold.py uniform(n, K)), recording the largest number of
// straight layers creased by any single turn. JSON: [{n, K, prog:[[ [H, sense], ...], ...]}],
// every turn moves the LEFT side, sense ±1 (+1 = M on a rising layer). Target: all M.
// No code shared with capfold.py or check.mjs.
import { readFileSync } from 'node:fs'
for (const { n, K, prog } of JSON.parse(readFileSync(process.argv[2], 'utf8'))) {
  const ink = new Int8Array(n + 2), p = new Float64Array(n + 2)
  let cost = 0, maxLayers = 0, tips = 0
  for (const phase of prog) {
    if (phase.length === 1) { const [H, s] = phase[0]; if (H < 1 || H > n) throw Error('exterior'); ink[H] = s; cost++; maxLayers = Math.max(maxLayers, 1); continue }
    // only sites within the phase's reach move relative to the rays; replay on a window
    let lo = Infinity, hi = -Infinity
    for (const [H] of phase) { lo = Math.min(lo, H); hi = Math.max(hi, H) }
    const c = phase[0][0], R = Math.max(hi - c, c - lo)
    const a = Math.max(0, c - R - 1), b = Math.min(n + 1, c + R + 1)
    for (let j = a; j <= b; j++) p[j] = j
    for (const [H, s] of phase) {
      if ((H - p[a]) * (p[a] - p[a + 1]) >= 0) throw Error(`crease beyond window left (n=${n} K=${K})`)
      if ((H - p[b]) * (p[b] - p[b - 1]) >= 0) throw Error(`crease beyond window right (n=${n} K=${K})`)
      let fresh = 0
      for (let j = a + 1; j < b; j++) if (p[j] === H) {
        if (p[j - 1] === p[j + 1]) { tips++; continue }
        ink[j] = p[j - 1] < p[j] ? s : -s; fresh++
      }
      if (!fresh) throw Error('turn creases nothing')
      maxLayers = Math.max(maxLayers, fresh)
      for (let j = a; j <= b; j++) if (p[j] < H) p[j] = 2 * H - p[j]
      cost++
    }
  }
  let bad = 0; for (let j = 1; j <= n; j++) if (ink[j] !== 1) bad++
  console.log(`n=${n} K=${K}: ${bad ? bad + ' sites wrong' : 'all M, legal'}; turns=${cost} (n/${(n / cost).toFixed(2)}; floor n/⌊K/2⌋=${Math.ceil(n / Math.floor(K / 2))}); most layers creased in one turn=${maxLayers} ${maxLayers <= K ? '≤ K' : '> K VIOLATION'}; tip contacts=${tips}`)
}
