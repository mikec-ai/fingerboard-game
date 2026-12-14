// Summarise out/sweep.jsonl: growth exponents (least squares on log2 work vs lg over lg>=14) and normalised constants.
import { readFileSync } from 'node:fs'
const rows = readFileSync(new URL('./out/sweep.jsonl', import.meta.url), 'utf8').trim().split('\n').map(JSON.parse)
const key = r => r.solver + ' ' + r.fam
const groups = Map.groupBy(rows, key)
const fit = (pts) => { const n = pts.length, mx = pts.reduce((a, p) => a + p[0], 0) / n, my = pts.reduce((a, p) => a + p[1], 0) / n
  return pts.reduce((a, p) => a + (p[0] - mx) * (p[1] - my), 0) / pts.reduce((a, p) => a + (p[0] - mx) ** 2, 0) }
console.log('solver family | exponent(work, lg 14..18) | at N=2^18: work/norm, slots or states /(N lg N), max level slots/N, maxHeavy, turns, ms')
for (const [k, g] of [...groups].sort()) {
  g.sort((a, b) => a.lg - b.lg)
  const big = g.filter(r => r.lg >= 14), e = fit(big.map(r => [+r.lg, Math.log2(r.work)])).toFixed(3), L = g.at(-1)
  if (L.solver === 'dyadic') console.log(k.padEnd(24), e, `lg=${L.lg} work/(N lg^2)=${L.workPerNlog2} slots/(N lg)=${L.slotsPerNlog} maxLvl/N=${Math.max(...g.map(r => r.maxLevelSlotsPerN))} maxHeavy=${Math.max(...g.map(r => r.maxHeavy))} alloc/(N lg)=${L.allocPerNlog} turns=${L.turns} ms=${L.ms}`)
  else console.log(k.padEnd(24), e, `lg=${L.lg} work/N^1.5=${L.workPerN15} b=${L.threshold} heavy=${L.heavy} allocWords=${L.allocWords} turns=${L.turns} ms=${L.ms}`)
}
