// Lower bounds (unit spacing): LB = max(ceil(lg(n+1)), rho_odd + rho_even), rho = longest run in a parity class.
import { readFileSync, existsSync } from 'node:fs'
export function runLB(p) {
  let tot = 0
  for (const par of [0, 1]) { let best = 0, cur = 0, last = ''
    for (let i = par; i < p.length; i += 2) { cur = p[i] === last ? cur + 1 : 1; last = p[i]; best = Math.max(best, cur) }
    tot += best }
  return tot
}
for (let n = 1; n <= 14; n++) { const f = new URL(`./data/n${n}.json`, import.meta.url); if (!existsSync(f)) continue
  let tight = 0, viol = 0, maxgap = 0, ex = '', cnt = 0
  for (const r of JSON.parse(readFileSync(f))) { cnt++
    const lb = Math.max(Math.ceil(Math.log2(n + 1)), runLB(r.p))
    if (lb > r.some) viol++
    if (lb === r.some) tight++
    if (r.some - lb > maxgap) { maxgap = r.some - lb; ex = `${r.p} some=${r.some} lb=${lb}` } }
  console.log(`n=${n}: LB violated ${viol}, tight ${tight}/${cnt}, max gap ${maxgap} ${ex}`) }
